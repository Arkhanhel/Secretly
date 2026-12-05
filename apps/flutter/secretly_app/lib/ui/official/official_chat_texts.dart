// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Тексты официального чата «Secretly» на всех языках приложения.
/// В базе только вид сообщения — текст берётся здесь в момент показа,
/// поэтому смена языка меняет и старые сообщения.
library;

import 'package:flutter/widgets.dart';

import '../../app/official_chat.dart';
import '../wave1_l10n.dart';

class OfficialChatTexts {
  const OfficialChatTexts._();

  static String name(BuildContext context) => 'Secretly';

  static String subtitle(BuildContext context) => wave1Text(
    context,
    ru: 'официальный чат',
    en: 'official chat',
    uk: 'офіційний чат',
    es: 'chat oficial',
    pt: 'chat oficial',
    ptBr: 'chat oficial',
    fr: 'chat officiel',
    de: 'offizieller Chat',
  );

  static String label(BuildContext context, OfficialNoticeKind kind) =>
      switch (kind) {
        // Имя — не переводится.
        OfficialNoticeKind.welcome => 'Secretly',
        OfficialNoticeKind.delivery => wave1Text(
          context,
          ru: 'Доставка',
          en: 'Delivery',
          uk: 'Доставка',
          es: 'Entrega',
          pt: 'Entrega',
          ptBr: 'Entrega',
          fr: 'Distribution',
          de: 'Zustellung',
        ),
        OfficialNoticeKind.backup => wave1Text(
          context,
          ru: 'Резервная копия',
          en: 'Backup',
          uk: 'Резервна копія',
          es: 'Copia de seguridad',
          pt: 'Cópia de segurança',
          ptBr: 'Backup',
          fr: 'Sauvegarde',
          de: 'Sicherung',
        ),
      };

  static String title(BuildContext context, OfficialNoticeKind kind) =>
      switch (kind) {
        OfficialNoticeKind.welcome => wave1Text(
          context,
          ru: 'Это официальный чат Secretly',
          en: 'This is the official Secretly chat',
          uk: 'Це офіційний чат Secretly',
          es: 'Este es el chat oficial de Secretly',
          pt: 'Este é o chat oficial do Secretly',
          ptBr: 'Este é o chat oficial do Secretly',
          fr: 'Voici le chat officiel de Secretly',
          de: 'Das ist der offizielle Secretly-Chat',
        ),
        OfficialNoticeKind.delivery => wave1Text(
          context,
          ru: 'Сообщения и звонки могут приходить с опозданием',
          en: 'Messages and calls may arrive late',
          uk: 'Повідомлення та дзвінки можуть надходити із запізненням',
          es: 'Los mensajes y las llamadas pueden llegar tarde',
          pt: 'Mensagens e chamadas podem chegar com atraso',
          ptBr: 'Mensagens e chamadas podem chegar com atraso',
          fr: 'Messages et appels peuvent arriver en retard',
          de: 'Nachrichten und Anrufe kommen evtl. verspätet an',
        ),
        OfficialNoticeKind.backup => wave1Text(
          context,
          ru: 'Сохраните резервную копию',
          en: 'Save a backup',
          uk: 'Збережіть резервну копію',
          es: 'Guarda una copia de seguridad',
          pt: 'Guarde uma cópia de segurança',
          ptBr: 'Salve um backup',
          fr: 'Enregistrez une sauvegarde',
          de: 'Legen Sie eine Sicherung an',
        ),
      };

  /// Абзацы сообщения.
  static List<String> body(BuildContext context, OfficialNotice notice) =>
      switch (notice.kind) {
        OfficialNoticeKind.welcome => [
          wave1Text(
            context,
            ru:
                'Здесь Secretly пишет о важном для вашего профиля: если что-то '
                'мешает доставке или пора сохранить копию. Ответить сюда '
                'нельзя — если нужна помощь, откройте Настройки → Поддержка.',
            en:
                'Secretly writes here about things that matter for your '
                'profile: when something blocks delivery or it is time to '
                'save a backup. You can’t reply here — for help, open '
                'Settings → Support.',
            uk:
                'Тут Secretly пише про важливе для вашого профілю: якщо щось '
                'заважає доставці або час зберегти копію. Відповісти сюди '
                'не можна — якщо потрібна допомога, відкрийте Налаштування → '
                'Підтримка.',
            es:
                'Aquí Secretly te avisa de lo importante para tu perfil: si '
                'algo bloquea la entrega o es hora de guardar una copia. No '
                'puedes responder aquí; si necesitas ayuda, abre Ajustes → '
                'Soporte.',
            pt:
                'Aqui o Secretly avisa sobre o que é importante para o seu '
                'perfil: se algo bloqueia a entrega ou é hora de guardar uma '
                'cópia. Não é possível responder aqui; para ajuda, abra '
                'Definições → Suporte.',
            ptBr:
                'Aqui o Secretly avisa sobre o que é importante para o seu '
                'perfil: se algo bloqueia a entrega ou é hora de salvar um '
                'backup. Não dá para responder aqui; para ajuda, abra '
                'Configurações → Suporte.',
            fr:
                'Ici, Secretly vous prévient de ce qui compte pour votre '
                'profil : si quelque chose bloque la distribution ou s’il est '
                'temps d’enregistrer une sauvegarde. Impossible de répondre '
                'ici ; pour de l’aide, ouvrez Réglages → Assistance.',
            de:
                'Hier informiert Secretly über Wichtiges für Ihr Profil: wenn '
                'etwas die Zustellung blockiert oder eine Sicherung fällig '
                'ist. Antworten ist hier nicht möglich – Hilfe gibt es unter '
                'Einstellungen → Support.',
          ),
          wave1Text(
            context,
            ru:
                'Secretly никогда не просит набор восстановления, код '
                'блокировки или оплату в чате. Чат «Secretly» без синего '
                'знака — не наш.',
            en:
                'Secretly never asks for your recovery kit, lock code or a '
                'payment in a chat. A “Secretly” chat without the blue badge '
                'is not ours.',
            uk:
                'Secretly ніколи не просить набір відновлення, код '
                'блокування чи оплату в чаті. Чат «Secretly» без синього '
                'знака — не наш.',
            es:
                'Secretly nunca pide tu kit de recuperación, tu código de '
                'bloqueo ni pagos en un chat. Un chat «Secretly» sin la '
                'insignia azul no es nuestro.',
            pt:
                'O Secretly nunca pede o kit de recuperação, o código de '
                'bloqueio nem pagamentos num chat. Um chat «Secretly» sem o '
                'selo azul não é nosso.',
            ptBr:
                'O Secretly nunca pede o kit de recuperação, o código de '
                'bloqueio nem pagamentos em um chat. Um chat “Secretly” sem o '
                'selo azul não é nosso.',
            fr:
                'Secretly ne demande jamais votre kit de récupération, votre '
                'code de verrouillage ni un paiement dans un chat. Un chat '
                '« Secretly » sans le badge bleu n’est pas le nôtre.',
            de:
                'Secretly fragt nie im Chat nach Ihrem Wiederherstellungs-Kit, '
                'Sperrcode oder einer Zahlung. Ein „Secretly“-Chat ohne das '
                'blaue Abzeichen ist nicht von uns.',
          ),
        ],
        OfficialNoticeKind.delivery => [
          wave1Text(
            context,
            ru: 'Система ограничивает Secretly на этом телефоне:',
            en: 'The system is restricting Secretly on this phone:',
            uk: 'Система обмежує Secretly на цьому телефоні:',
            es: 'El sistema está limitando Secretly en este teléfono:',
            pt: 'O sistema está a limitar o Secretly neste telefone:',
            ptBr: 'O sistema está limitando o Secretly neste celular:',
            fr: 'Le système limite Secretly sur ce téléphone :',
            de: 'Das System schränkt Secretly auf diesem Telefon ein:',
          ),
          for (final issue in notice.issues) '•  ${_issue(context, issue)}',
          wave1Text(
            context,
            ru: 'Нажмите «Исправить» — это займёт минуту.',
            en: 'Tap “Fix” — it takes a minute.',
            uk: 'Натисніть «Виправити» — це займе хвилину.',
            es: 'Toca «Solucionar»: lleva un minuto.',
            pt: 'Toque em «Corrigir» — demora um minuto.',
            ptBr: 'Toque em “Corrigir” — leva um minuto.',
            fr: 'Touchez « Corriger » : cela prend une minute.',
            de: 'Tippen Sie auf „Beheben“ – das dauert eine Minute.',
          ),
        ],
        OfficialNoticeKind.backup => [
          wave1Text(
            context,
            ru:
                'Переписка хранится только на ваших устройствах. Если телефон '
                'потеряется, а копии не будет, вернуть сообщения не сможет '
                'никто — даже мы.',
            en:
                'Your chats live only on your devices. If the phone is lost '
                'and there is no backup, nobody can bring the messages back — '
                'not even us.',
            uk:
                'Листування зберігається лише на ваших пристроях. Якщо '
                'телефон загубиться, а копії не буде, повернути повідомлення '
                'не зможе ніхто — навіть ми.',
            es:
                'Tus chats solo están en tus dispositivos. Si pierdes el '
                'teléfono y no hay copia, nadie podrá recuperar los mensajes, '
                'ni siquiera nosotros.',
            pt:
                'As suas conversas ficam só nos seus dispositivos. Se perder o '
                'telefone sem cópia, ninguém consegue recuperar as mensagens — '
                'nem nós.',
            ptBr:
                'Suas conversas ficam só nos seus aparelhos. Se perder o '
                'celular sem backup, ninguém consegue recuperar as mensagens — '
                'nem nós.',
            fr:
                'Vos discussions ne sont que sur vos appareils. Si le '
                'téléphone est perdu sans sauvegarde, personne ne pourra '
                'récupérer les messages, pas même nous.',
            de:
                'Ihre Chats liegen nur auf Ihren Geräten. Geht das Telefon '
                'ohne Sicherung verloren, kann niemand die Nachrichten '
                'zurückholen – auch wir nicht.',
          ),
        ],
      };

  /// Мелкая приписка под текстом (или `null`).
  static String? note(BuildContext context, OfficialNotice notice) =>
      switch (notice.kind) {
        OfficialNoticeKind.backup => wave1Text(
          context,
          ru:
              'Напоминание создано на этом устройстве: сервер не знает, есть '
              'ли у вас копия.',
          en:
              'This reminder was created on this device: the server does not '
              'know whether you have a backup.',
          uk:
              'Нагадування створено на цьому пристрої: сервер не знає, чи є у '
              'вас копія.',
          es:
              'Este aviso se creó en este dispositivo: el servidor no sabe si '
              'tienes una copia.',
          pt:
              'Este lembrete foi criado neste dispositivo: o servidor não sabe '
              'se tem uma cópia.',
          ptBr:
              'Este lembrete foi criado neste aparelho: o servidor não sabe se '
              'você tem um backup.',
          fr:
              'Ce rappel a été créé sur cet appareil : le serveur ne sait pas '
              'si vous avez une sauvegarde.',
          de:
              'Diese Erinnerung entstand auf diesem Gerät: Der Server weiß '
              'nicht, ob Sie eine Sicherung haben.',
        ),
        _ => null,
      };

  static String _issue(BuildContext context, OfficialDeliveryIssue issue) =>
      switch (issue) {
        OfficialDeliveryIssue.notificationsDisabled => wave1Text(
          context,
          ru: 'уведомления выключены',
          en: 'notifications are off',
          uk: 'сповіщення вимкнено',
          es: 'las notificaciones están desactivadas',
          pt: 'as notificações estão desativadas',
          ptBr: 'as notificações estão desativadas',
          fr: 'les notifications sont désactivées',
          de: 'Mitteilungen sind aus',
        ),
        OfficialDeliveryIssue.batteryRestricted => wave1Text(
          context,
          ru: 'для приложения включена экономия батареи',
          en: 'battery optimisation is on for the app',
          uk: 'для застосунку ввімкнено економію батареї',
          es: 'la optimización de batería está activa para la app',
          pt: 'a otimização de bateria está ativa para a app',
          ptBr: 'a otimização de bateria está ativa para o app',
          fr: 'l’optimisation de la batterie est active pour l’app',
          de: 'Akku-Optimierung ist für die App aktiv',
        ),
        OfficialDeliveryIssue.backgroundDataBlocked => wave1Text(
          context,
          ru: 'фоновые данные ограничены',
          en: 'background data is restricted',
          uk: 'фонові дані обмежено',
          es: 'los datos en segundo plano están limitados',
          pt: 'os dados em segundo plano estão limitados',
          ptBr: 'os dados em segundo plano estão limitados',
          fr: 'les données en arrière-plan sont limitées',
          de: 'Hintergrunddaten sind eingeschränkt',
        ),
        OfficialDeliveryIssue.backgroundRefreshOff => wave1Text(
          context,
          ru: 'фоновое обновление выключено',
          en: 'Background App Refresh is off',
          uk: 'фонове оновлення вимкнено',
          es: 'la actualización en segundo plano está desactivada',
          pt: 'a atualização em segundo plano está desativada',
          ptBr: 'a atualização em segundo plano está desativada',
          fr: 'l’actualisation en arrière-plan est désactivée',
          de: 'Hintergrundaktualisierung ist aus',
        ),
      };

  static String action(BuildContext context, OfficialNoticeKind kind) =>
      switch (kind) {
        OfficialNoticeKind.delivery => wave1Text(
          context,
          ru: 'Исправить',
          en: 'Fix',
          uk: 'Виправити',
          es: 'Solucionar',
          pt: 'Corrigir',
          ptBr: 'Corrigir',
          fr: 'Corriger',
          de: 'Beheben',
        ),
        OfficialNoticeKind.backup => wave1Text(
          context,
          ru: 'Сохранить копию',
          en: 'Save a backup',
          uk: 'Зберегти копію',
          es: 'Guardar copia',
          pt: 'Guardar cópia',
          ptBr: 'Salvar backup',
          fr: 'Enregistrer',
          de: 'Sichern',
        ),
        OfficialNoticeKind.welcome => '',
      };

  static String resolved(BuildContext context) => wave1Text(
    context,
    ru: 'Исправлено',
    en: 'Fixed',
    uk: 'Виправлено',
    es: 'Solucionado',
    pt: 'Corrigido',
    ptBr: 'Corrigido',
    fr: 'Corrigé',
    de: 'Behoben',
  );

  static String pinned(BuildContext context) => wave1Text(
    context,
    ru: 'Закреплено',
    en: 'Pinned',
    uk: 'Закріплено',
    es: 'Fijado',
    pt: 'Fixado',
    ptBr: 'Fixado',
    fr: 'Épinglé',
    de: 'Angeheftet',
  );

  static String categories(BuildContext context) => wave1Text(
    context,
    ru: 'Что показывать',
    en: 'What to show',
    uk: 'Що показувати',
    es: 'Qué mostrar',
    pt: 'O que mostrar',
    ptBr: 'O que mostrar',
    fr: 'Quoi afficher',
    de: 'Was anzeigen',
  );

  static String securityAlways(BuildContext context) => wave1Text(
    context,
    ru: 'Безопасность показывается всегда: это единственный способ узнать о чужом входе.',
    en: 'Security is always shown: it is the only way to learn about someone else signing in.',
    uk: 'Безпека показується завжди: це єдиний спосіб дізнатися про чужий вхід.',
    es: 'La seguridad se muestra siempre: es la única forma de saber de un acceso ajeno.',
    pt: 'A segurança é sempre mostrada: é a única forma de saber de um acesso alheio.',
    ptBr: 'A segurança é sempre mostrada: é a única forma de saber de um acesso de outra pessoa.',
    fr: 'La sécurité est toujours affichée : c’est le seul moyen d’apprendre une connexion étrangère.',
    de: 'Sicherheit wird immer angezeigt: nur so erfahren Sie von fremden Anmeldungen.',
  );

  static String today(BuildContext context) => wave1Text(
    context,
    ru: 'Сегодня',
    en: 'Today',
    uk: 'Сьогодні',
    es: 'Hoy',
    pt: 'Hoje',
    ptBr: 'Hoje',
    fr: 'Aujourd’hui',
    de: 'Heute',
  );

  static String yesterday(BuildContext context) => wave1Text(
    context,
    ru: 'Вчера',
    en: 'Yesterday',
    uk: 'Учора',
    es: 'Ayer',
    pt: 'Ontem',
    ptBr: 'Ontem',
    fr: 'Hier',
    de: 'Gestern',
  );

  static String mute(BuildContext context) => wave1Text(
    context,
    ru: 'Без звука',
    en: 'Mute',
    uk: 'Без звуку',
    es: 'Silenciar',
    pt: 'Silenciar',
    ptBr: 'Silenciar',
    fr: 'Silencieux',
    de: 'Stumm',
  );

  static String unmute(BuildContext context) => wave1Text(
    context,
    ru: 'Включить звук',
    en: 'Unmute',
    uk: 'Увімкнути звук',
    es: 'Activar sonido',
    pt: 'Ativar som',
    ptBr: 'Ativar som',
    fr: 'Réactiver',
    de: 'Ton an',
  );

  static String markRead(BuildContext context) => wave1Text(
    context,
    ru: 'Прочитано',
    en: 'Mark as read',
    uk: 'Прочитано',
    es: 'Marcar como leído',
    pt: 'Marcar como lido',
    ptBr: 'Marcar como lido',
    fr: 'Marquer comme lu',
    de: 'Als gelesen markieren',
  );
}
