// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
//! Официальный чат «Secretly», этап 2 (27.11.2026): общая подписанная лента.
//!
//! Посты готовит и подписывает админ-панель на компьютере владельца
//! (редакционный ключ Ed25519 есть только там). Relay хранит ТОЧНЫЕ байты и
//! подпись и раздаёт одинаковую для всех ленту — кто что прочитал, сервер не
//! знает. Приложение проверяет подпись ключом, зашитым в сборку.
//!
//! Если на сервере задан открытый ключ (`SECRETLY_RELAY_OFFICIAL_PUBKEYS`),
//! relay проверяет подпись сам и неподписанное не принимает: украденный
//! внутренний ключ сервера не даёт опубликовать пост.
//!
//! ТЗ: `docs/OFFICIAL_CHAT_STAGE2_PLAN_2026-11-27.md`.

use axum::extract::{Path, Query, State};
use axum::http::{HeaderMap, StatusCode, header};
use axum::Json;
use base64::Engine as _;
use ed25519_dalek::{Signature, VerifyingKey};
use serde::{Deserialize, Serialize};

use super::{AppState, internal_key_matches, is_app_asset_hash, now_ms, sha256_hex_lower};
use crate::store::OfficialInsert;

/// Пост — короткий текст, ссылки и описание картинки; 32 КБ с запасом.
pub(crate) const OFFICIAL_RAW_MAX: usize = 32 * 1024;
/// Картинка баннера: панель сжимает до ~300 КБ, сервер держит предел.
pub(crate) const OFFICIAL_ASSET_MAX: usize = 600 * 1024;
const FEED_PAGE: i64 = 200;

pub(crate) const OFFICIAL_KINDS: &[&str] =
    &["security", "update", "news", "tip", "promo", "giveaway"];

/// Открытые редакционные ключи из окружения (base64, через запятую).
pub(crate) fn official_pubkeys_from_env() -> Vec<VerifyingKey> {
    parse_pubkeys(&std::env::var("SECRETLY_RELAY_OFFICIAL_PUBKEYS").unwrap_or_default())
}

pub(crate) fn parse_pubkeys(raw: &str) -> Vec<VerifyingKey> {
    raw.split(',')
        .filter_map(|p| {
            let bytes = base64::engine::general_purpose::STANDARD
                .decode(p.trim())
                .ok()?;
            let arr: [u8; 32] = bytes.try_into().ok()?;
            VerifyingKey::from_bytes(&arr).ok()
        })
        .collect()
}

/// Что за пост: `(post_id для таблицы, kind)`.
#[derive(Debug, PartialEq, Eq)]
pub(crate) struct OfficialMeta {
    pub post_id: String,
    pub kind: String,
}

fn is_post_id(s: &str) -> bool {
    !s.is_empty()
        && s.len() <= 64
        && s.bytes()
            .all(|b| b.is_ascii_lowercase() || b.is_ascii_digit() || b == b'-')
}

/// Разбор и проверка поста. Подпись — по точным байтам `raw`.
pub(crate) fn validate_official(
    raw: &str,
    sig_b64: &str,
    pubkeys: &[VerifyingKey],
) -> Result<OfficialMeta, String> {
    if raw.is_empty() || raw.len() > OFFICIAL_RAW_MAX {
        return Err("bad raw size".into());
    }
    let sig_bytes = base64::engine::general_purpose::STANDARD
        .decode(sig_b64.trim())
        .map_err(|_| "bad sig".to_string())?;
    let sig_arr: [u8; 64] = sig_bytes
        .try_into()
        .map_err(|_| "bad sig length".to_string())?;
    if !pubkeys.is_empty() {
        let sig = Signature::from_bytes(&sig_arr);
        if !pubkeys
            .iter()
            .any(|k| k.verify_strict(raw.as_bytes(), &sig).is_ok())
        {
            return Err("signature does not verify".into());
        }
    }
    let v: serde_json::Value = serde_json::from_str(raw).map_err(|_| "raw is not json")?;
    let obj = v.as_object().ok_or("raw is not an object")?;
    if obj.get("v").and_then(|x| x.as_i64()) != Some(1) {
        return Err("unsupported version".into());
    }
    if let Some(target) = obj.get("retract") {
        let id = target.as_str().ok_or("bad retract")?;
        if !is_post_id(id) {
            return Err("bad retract id".into());
        }
        return Ok(OfficialMeta {
            post_id: format!("retract:{id}"),
            kind: "retract".into(),
        });
    }
    let id = obj.get("id").and_then(|x| x.as_str()).ok_or("missing id")?;
    if !is_post_id(id) {
        return Err("bad id".into());
    }
    let kind = obj
        .get("kind")
        .and_then(|x| x.as_str())
        .ok_or("missing kind")?;
    if !OFFICIAL_KINDS.contains(&kind) {
        return Err("unknown kind".into());
    }
    let content = obj
        .get("content")
        .and_then(|x| x.as_object())
        .ok_or("missing content")?;
    // Обязательные языки (Р-7): без них пост не уходит.
    for lang in ["ru", "uk", "en"] {
        let title = content
            .get(lang)
            .and_then(|c| c.get("title"))
            .and_then(|t| t.as_str())
            .unwrap_or("");
        if title.trim().is_empty() {
            return Err(format!("missing {lang} title"));
        }
    }
    Ok(OfficialMeta {
        post_id: id.to_string(),
        kind: kind.to_string(),
    })
}

// ── Лента ────────────────────────────────────────────────────────────────

#[derive(Deserialize)]
pub(crate) struct FeedQuery {
    #[serde(default)]
    after: i64,
}

#[derive(Serialize)]
pub(crate) struct FeedPost {
    seq: i64,
    raw: String,
    sig: String,
}

#[derive(Serialize)]
pub(crate) struct FeedResp {
    posts: Vec<FeedPost>,
    last_seq: i64,
}

/// `GET /v1/official/feed?after=N` — одинаковый ответ для всех, без
/// идентификаторов; кеш на минуту.
pub(crate) async fn http_official_feed(
    Query(q): Query<FeedQuery>,
    State(state): State<AppState>,
) -> Result<([(header::HeaderName, &'static str); 1], Json<FeedResp>), (StatusCode, String)> {
    let after = q.after.max(0);
    let rows = state
        .store
        .official_posts_after(after, FEED_PAGE)
        .await
        .map_err(|e| (StatusCode::INTERNAL_SERVER_ERROR, e))?;
    let last_seq = state
        .store
        .official_last_seq()
        .await
        .map_err(|e| (StatusCode::INTERNAL_SERVER_ERROR, e))?;
    Ok((
        [(header::CACHE_CONTROL, "public, max-age=60")],
        Json(FeedResp {
            posts: rows
                .into_iter()
                .map(|r| FeedPost {
                    seq: r.seq,
                    raw: r.raw,
                    sig: r.sig,
                })
                .collect(),
            last_seq,
        }),
    ))
}

// ── Картинки ─────────────────────────────────────────────────────────────

/// Картинка по виду первых байтов: только PNG, JPEG, WebP.
pub(crate) fn sniff_image(data: &[u8]) -> Option<&'static str> {
    if data.starts_with(&[0x89, b'P', b'N', b'G']) {
        Some("image/png")
    } else if data.starts_with(&[0xFF, 0xD8, 0xFF]) {
        Some("image/jpeg")
    } else if data.len() > 12 && &data[0..4] == b"RIFF" && &data[8..12] == b"WEBP" {
        Some("image/webp")
    } else {
        None
    }
}

/// `GET /v1/official/assets/{sha256}` — картинка поста. Хеш — внутри
/// подписанного поста, поэтому подменить картинку нельзя; адрес один на
/// всех — по загрузке не понять, кто открыл.
pub(crate) async fn http_official_asset(
    Path(sha256_hex): Path<String>,
    State(state): State<AppState>,
) -> Result<([(header::HeaderName, &'static str); 2], Vec<u8>), (StatusCode, String)> {
    if !is_app_asset_hash(&sha256_hex) {
        return Err((StatusCode::BAD_REQUEST, "bad hash".into()));
    }
    let data = tokio::fs::read(state.official_assets_dir.join(&sha256_hex))
        .await
        .map_err(|_| (StatusCode::NOT_FOUND, "not found".into()))?;
    if sha256_hex_lower(&data) != sha256_hex {
        tracing::warn!(requested = %sha256_hex, "official asset hash mismatch on disk");
        return Err((StatusCode::INTERNAL_SERVER_ERROR, "hash mismatch".into()));
    }
    let ct = sniff_image(&data).unwrap_or("application/octet-stream");
    Ok((
        [
            (header::CONTENT_TYPE, ct),
            (header::CACHE_CONTROL, "public, max-age=31536000, immutable"),
        ],
        data,
    ))
}

// ── Администратор (внутренний ключ) ─────────────────────────────────────

#[derive(Deserialize)]
pub(crate) struct PublishReq {
    raw: String,
    sig: String,
}

#[derive(Serialize)]
pub(crate) struct PublishResp {
    ok: bool,
    seq: i64,
    post_id: String,
    repeated: bool,
}

/// `POST /v1/official/admin/publish` — пост или надгробие.
pub(crate) async fn http_official_admin_publish(
    headers: HeaderMap,
    State(state): State<AppState>,
    Json(req): Json<PublishReq>,
) -> Result<Json<PublishResp>, (StatusCode, String)> {
    if !internal_key_matches(&state, &headers) {
        return Err((StatusCode::UNAUTHORIZED, "internal key required".into()));
    }
    let meta = validate_official(&req.raw, &req.sig, &state.official_pubkeys)
        .map_err(|e| (StatusCode::BAD_REQUEST, e))?;
    let res = state
        .store
        .official_post_insert(&meta.post_id, &meta.kind, &req.raw, req.sig.trim(), now_ms())
        .await
        .map_err(|e| (StatusCode::INTERNAL_SERVER_ERROR, e))?;
    let (seq, repeated) = match res {
        OfficialInsert::Inserted(seq) => (seq, false),
        OfficialInsert::Same(seq) => (seq, true),
        OfficialInsert::Conflict => {
            return Err((
                StatusCode::CONFLICT,
                "post id already published with other content — publish a new id".into(),
            ));
        }
    };
    tracing::info!(post_id = %meta.post_id, kind = %meta.kind, seq, repeated, "official post published");
    Ok(Json(PublishResp {
        ok: true,
        seq,
        post_id: meta.post_id,
        repeated,
    }))
}

#[derive(Deserialize)]
pub(crate) struct AssetReq {
    data_b64: String,
}

#[derive(Serialize)]
pub(crate) struct AssetResp {
    ok: bool,
    sha256: String,
    bytes: usize,
    content_type: &'static str,
}

/// `POST /v1/official/admin/asset` — картинка; имя файла = её SHA-256.
pub(crate) async fn http_official_admin_asset(
    headers: HeaderMap,
    State(state): State<AppState>,
    Json(req): Json<AssetReq>,
) -> Result<Json<AssetResp>, (StatusCode, String)> {
    if !internal_key_matches(&state, &headers) {
        return Err((StatusCode::UNAUTHORIZED, "internal key required".into()));
    }
    let data = base64::engine::general_purpose::STANDARD
        .decode(req.data_b64.trim())
        .map_err(|_| (StatusCode::BAD_REQUEST, "bad base64".to_string()))?;
    if data.is_empty() || data.len() > OFFICIAL_ASSET_MAX {
        return Err((StatusCode::PAYLOAD_TOO_LARGE, "bad image size".into()));
    }
    let ct = sniff_image(&data)
        .ok_or((StatusCode::UNSUPPORTED_MEDIA_TYPE, "png, jpeg or webp only".to_string()))?;
    let sha = sha256_hex_lower(&data);
    let dir = state.official_assets_dir.as_ref().clone();
    tokio::fs::create_dir_all(&dir)
        .await
        .map_err(|e| (StatusCode::INTERNAL_SERVER_ERROR, e.to_string()))?;
    let path = dir.join(&sha);
    if tokio::fs::metadata(&path).await.is_err() {
        // Сначала во временный файл, потом переименование: недописанный файл
        // под именем-хешем никогда не появится.
        let tmp = dir.join(format!("{sha}.tmp"));
        tokio::fs::write(&tmp, &data)
            .await
            .map_err(|e| (StatusCode::INTERNAL_SERVER_ERROR, e.to_string()))?;
        tokio::fs::rename(&tmp, &path)
            .await
            .map_err(|e| (StatusCode::INTERNAL_SERVER_ERROR, e.to_string()))?;
    }
    Ok(Json(AssetResp {
        ok: true,
        sha256: sha,
        bytes: data.len(),
        content_type: ct,
    }))
}

#[derive(Serialize)]
pub(crate) struct AdminListItem {
    seq: i64,
    post_id: String,
    kind: String,
    raw: String,
    created_at_ms: i64,
}

/// `GET /v1/official/admin/list` — всё опубликованное (для панели).
pub(crate) async fn http_official_admin_list(
    headers: HeaderMap,
    State(state): State<AppState>,
) -> Result<Json<Vec<AdminListItem>>, (StatusCode, String)> {
    if !internal_key_matches(&state, &headers) {
        return Err((StatusCode::UNAUTHORIZED, "internal key required".into()));
    }
    let rows = state
        .store
        .official_posts_after(0, 10_000)
        .await
        .map_err(|e| (StatusCode::INTERNAL_SERVER_ERROR, e))?;
    Ok(Json(
        rows.into_iter()
            .map(|r| AdminListItem {
                seq: r.seq,
                post_id: r.post_id,
                kind: r.kind,
                raw: r.raw,
                created_at_ms: r.created_at_ms,
            })
            .collect(),
    ))
}

#[cfg(test)]
mod tests {
    use super::*;
    use ed25519_dalek::{Signer, SigningKey};

    fn key() -> SigningKey {
        SigningKey::from_bytes(&[7u8; 32])
    }

    fn sign(k: &SigningKey, raw: &str) -> String {
        base64::engine::general_purpose::STANDARD.encode(k.sign(raw.as_bytes()).to_bytes())
    }

    const POST: &str = r#"{"v":1,"id":"2026-12-01-ny","kind":"news","content":{"ru":{"title":"Привет"},"uk":{"title":"Привіт"},"en":{"title":"Hi"}}}"#;

    #[test]
    fn valid_post_with_and_without_server_key() {
        let k = key();
        let sig = sign(&k, POST);
        let meta = validate_official(POST, &sig, &[k.verifying_key()]).unwrap();
        assert_eq!(meta.post_id, "2026-12-01-ny");
        assert_eq!(meta.kind, "news");
        // Без ключа на сервере — только формат (подпись проверит приложение).
        assert!(validate_official(POST, &sig, &[]).is_ok());
    }

    #[test]
    fn wrong_signature_or_changed_bytes_rejected() {
        let k = key();
        let other = SigningKey::from_bytes(&[9u8; 32]);
        let sig = sign(&other, POST);
        assert!(validate_official(POST, &sig, &[k.verifying_key()]).is_err());
        let good = sign(&k, POST);
        let changed = POST.replace("Hi", "Hi!");
        assert!(validate_official(&changed, &good, &[k.verifying_key()]).is_err());
    }

    #[test]
    fn required_languages_kind_and_id() {
        let k = key();
        let no_uk = r#"{"v":1,"id":"a","kind":"news","content":{"ru":{"title":"x"},"en":{"title":"y"}}}"#;
        assert!(validate_official(no_uk, &sign(&k, no_uk), &[]).unwrap_err().contains("uk"));
        let bad_kind = POST.replace("\"news\"", "\"ads\"");
        assert!(validate_official(&bad_kind, &sign(&k, &bad_kind), &[]).is_err());
        let bad_id = POST.replace("2026-12-01-ny", "../x");
        assert!(validate_official(&bad_id, &sign(&k, &bad_id), &[]).is_err());
        let v2 = POST.replace("\"v\":1", "\"v\":2");
        assert!(validate_official(&v2, &sign(&k, &v2), &[]).is_err());
    }

    #[test]
    fn retract_is_its_own_row() {
        let k = key();
        let raw = r#"{"v":1,"retract":"2026-12-01-ny","at_ms":1}"#;
        let meta = validate_official(raw, &sign(&k, raw), &[k.verifying_key()]).unwrap();
        assert_eq!(meta.post_id, "retract:2026-12-01-ny");
        assert_eq!(meta.kind, "retract");
    }

    #[test]
    fn oversized_and_bad_sig_rejected() {
        let big = format!("{{\"v\":1,\"pad\":\"{}\"}}", "x".repeat(OFFICIAL_RAW_MAX));
        assert!(validate_official(&big, &sign(&key(), &big), &[]).is_err());
        assert!(validate_official(POST, "not-base64!", &[]).is_err());
    }

    /// Образец из админ-панели (`apps/admin/lib/official_compose.dart`):
    /// relay принимает то, что подписала консоль, по тем же байтам.
    #[test]
    fn admin_console_sample_verifies() {
        let raw = r#"{"v":1,"id":"2026-12-01-news-ab12","kind":"news","priority":"normal","published_at_ms":1000,"expires_at_ms":0,"pin":false,"key_id":"ed1","audience":{"platforms":[],"min_build":0,"max_build":0,"locales":[],"rollout_pct":100},"content":{"ru":{"title":"Новое","body":"Текст\n\nВторой абзац"},"uk":{"title":"Нове","body":""},"en":{"title":"New","body":""}},"buttons":[{"labels":{"ru":"Подробнее","uk":"Детальніше","en":"More"},"action":"url","target":"https://secretlyapp.com/x"}]}"#;
        let sig = "jUAxRwCmzWz7Kht2rHIWrbau/6/pkJjlVec02mI+dPovhlARyzuyXbG85ZMX2yTtHCLjTu8/s3hnGlDxfCG2BA==";
        let keys = parse_pubkeys("T391fx4riqyVMlT4e9LLpxDwx0XMWvh2b7WWWLSZSws=");
        let meta = validate_official(raw, sig, &keys).unwrap();
        assert_eq!(meta.post_id, "2026-12-01-news-ab12");
    }

    #[test]
    fn pubkeys_parse_skips_garbage() {
        let k = key();
        let b64 = base64::engine::general_purpose::STANDARD.encode(k.verifying_key().to_bytes());
        assert_eq!(parse_pubkeys(&format!("{b64}, nonsense ,")).len(), 1);
        assert!(parse_pubkeys("").is_empty());
    }

    #[test]
    fn sniff_only_images() {
        assert_eq!(sniff_image(&[0x89, b'P', b'N', b'G', 0]), Some("image/png"));
        assert_eq!(sniff_image(&[0xFF, 0xD8, 0xFF, 0xE0]), Some("image/jpeg"));
        let mut webp = b"RIFF\0\0\0\0WEBPVP8 ".to_vec();
        webp.push(0);
        assert_eq!(sniff_image(&webp), Some("image/webp"));
        assert_eq!(sniff_image(b"<svg"), None);
    }
}
