// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Secretly';

  @override
  String get starting => 'Iniciando…';

  @override
  String get encrypting => 'Cifrando…';

  @override
  String errorPrefix(Object error) {
    return 'Error: $error';
  }

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get notificationsSection => 'Notificaciones';

  @override
  String get languageSection => 'Idioma';

  @override
  String get comingSoon => 'Próximamente';

  @override
  String get idsTitle => 'IDs';

  @override
  String get profileIdLabel => 'ID de perfil';

  @override
  String get deviceIdLabel => 'ID de dispositivo';

  @override
  String get profileIdShort => 'Perfil';

  @override
  String get deviceIdShort => 'Dispositivo';

  @override
  String get copy => 'Copiar';

  @override
  String get copied => 'Copiado';

  @override
  String get copyBoth => 'Copiar ambos';

  @override
  String get openMyId => 'Abrir mi ID';

  @override
  String get close => 'Cerrar';

  @override
  String get tabChats => 'Chats';

  @override
  String get tabGroups => 'Salas';

  @override
  String get tabContacts => 'Contactos';

  @override
  String get tabProfile => 'Perfil';

  @override
  String get accountSection => 'Cuenta';

  @override
  String get chatsSection => 'Chats';

  @override
  String get privacySection => 'Privacidad';

  @override
  String get devicesSection => 'Dispositivos';

  @override
  String get systemSection => 'Sistema';

  @override
  String get languageSystemDefault => 'Predeterminado del sistema';

  @override
  String languageSystemCurrent(Object language) {
    return 'Sistema ($language)';
  }

  @override
  String get languageChooseAppLanguage => 'Elegir idioma de la app';

  @override
  String get languageAvailableWave1 => 'Disponible: inglés, ruso, ucraniano, español, portugués (Brasil), francés y alemán. También puedes usar el idioma del sistema.';

  @override
  String get languageMessageTranslation => 'Traducción de mensajes';

  @override
  String get languageShowTranslateButton => 'Mostrar botón Traducir';

  @override
  String get languageTranslateWholeChats => 'Traducir chats completos';

  @override
  String get favoritesTitle => 'Favoritos';

  @override
  String get favoritesSubtitle => 'Tus notas personales';

  @override
  String get favoritesEmptyTitle => 'Aún no hay favoritos';

  @override
  String get favoritesEmptySubtitle => 'Envía mensajes, archivos y notas aquí para mantenerlos privados en tus dispositivos.';

  @override
  String get favoritesPersonalNotebookLabel => 'Notas personales';

  @override
  String get more => 'Más';

  @override
  String get stickersRecent => 'Stickers recientes';

  @override
  String get searchStickers => 'Buscar stickers';

  @override
  String get noStickersFound => 'No se encontraron stickers';

  @override
  String get noRecentStickers => 'Tus stickers recientes aparecerán aquí';

  @override
  String get cancelSelection => 'Cancelar selección';

  @override
  String get chatsTitle => 'Chats';

  @override
  String get newChat => 'Nuevo chat';

  @override
  String get openContactsToStartChat => 'Abre Contactos para iniciar un chat';

  @override
  String get noChatsYet => 'Aún no hay chats';

  @override
  String get openDemoChat => 'Abrir chat de demostración';

  @override
  String get archive => 'Archivar';

  @override
  String get unarchive => 'Desarchivar';

  @override
  String get pin => 'Fijar';

  @override
  String get unpin => 'Desfijar';

  @override
  String get clearHistory => 'Borrar historial';

  @override
  String archiveHeader(Object count) {
    return 'Archivo ($count)';
  }

  @override
  String deleteChatsConfirmTitle(Object count) {
    return '¿Eliminar $count chat(s)?';
  }

  @override
  String get deleteChatsConfirmBody => 'Esto elimina los chats solo de este dispositivo.';

  @override
  String clearHistoryConfirmTitle(Object count) {
    return '¿Borrar el historial de $count chat(s)?';
  }

  @override
  String get clearHistoryConfirmBody => 'Esto elimina los mensajes solo de este dispositivo.';

  @override
  String get contactsTitle => 'Contactos';

  @override
  String get contactsTab => 'Contactos';

  @override
  String get requestsTab => 'Solicitudes';

  @override
  String get addContact => 'Añadir contacto';

  @override
  String get deleteContact => 'Eliminar contacto';

  @override
  String get noContactsYet => 'Aún no hay contactos';

  @override
  String get noRequests => 'No hay solicitudes';

  @override
  String get secretlyIdLabel => 'Secretly ID';

  @override
  String get secretlyIdHint => 'XXXX-XXXX-...-CHECK';

  @override
  String get nameOptionalLabel => 'Nombre (opcional)';

  @override
  String get scanContactQrTitle => 'Escanear QR de contacto';

  @override
  String get qrMissingSecretlyId => 'El QR no contiene un Secretly ID';

  @override
  String get differentServerTitle => 'Servidor diferente';

  @override
  String differentServerBody(Object qrServer, Object appServer) {
    return 'Este QR pertenece a otro servidor.\n\nServidor del QR: $qrServer\nEsta app: $appServer\n\nInstala el mismo APK/servidor en ambos teléfonos.';
  }

  @override
  String get contactActionProfileNotFound => 'No se encontró ese Secretly ID en este servidor.';

  @override
  String get contactActionTransportBlocked => 'Esta acción no está disponible porque la app está vinculada a otro servidor.';

  @override
  String get contactActionServiceUnavailable => 'El servidor no está disponible ahora. Inténtalo de nuevo en un momento.';

  @override
  String get contactActionCallsDisabled => 'Las llamadas están desactivadas en los ajustes de privacidad.';

  @override
  String get contactActionCallsDisabledForContact => 'Las llamadas están desactivadas para este contacto.';

  @override
  String get callServiceUnavailable => 'El servicio de llamadas no está disponible ahora.';

  @override
  String get callAlreadyInProgress => 'Ya hay otra llamada en curso.';

  @override
  String get callIceUnavailable => 'La configuración segura de la llamada no está disponible ahora. Inténtalo de nuevo en un momento.';

  @override
  String get callPermissionDenied => 'El acceso al micrófono o a la cámara está bloqueado. Concede permisos e inténtalo de nuevo.';

  @override
  String get callNegotiationFailed => 'No se pudo establecer la llamada segura. Inténtalo de nuevo.';

  @override
  String get callConnectionInterrupted => 'La conexión de la llamada se interrumpió. Inténtalo de nuevo.';

  @override
  String get callActionGeneric => 'No se pudo iniciar la llamada. Inténtalo de nuevo.';

  @override
  String get callEncryptedBadge => 'Cifrado de extremo a extremo';

  @override
  String get incomingVideoCall => 'Videollamada entrante';

  @override
  String get incomingVoiceCall => 'Llamada de voz entrante';

  @override
  String get callDecline => 'Rechazar';

  @override
  String get callConnectionUnstable => 'Conexión inestable';

  @override
  String get callNetworkVeryWeak => 'Señal de red muy débil';

  @override
  String get callNetworkWeak => 'Señal de red débil';

  @override
  String get callEnded => 'Llamada finalizada';

  @override
  String get callReplacedByNewerAttempt => 'La llamada fue reemplazada por un intento más reciente';

  @override
  String get callDeclined => 'Llamada rechazada';

  @override
  String get callYouDeclined => 'Rechazaste';

  @override
  String get callNoAnswer => 'Sin respuesta';

  @override
  String get callConnectionError => 'Error de conexión';

  @override
  String get callVideoUnavailable => 'Video no disponible';

  @override
  String get callWaitingForRemoteVideo => 'Esperando el video remoto...';

  @override
  String get callAttachingRemoteVideo => 'Adjuntando video remoto...';

  @override
  String get callStartingRemoteVideo => 'Iniciando video remoto...';

  @override
  String get callRemoteVideoNotArriving => 'El video remoto no está llegando';

  @override
  String get callRemoteVideoBindFailed => 'No se pudo vincular el flujo de video remoto';

  @override
  String get callRemoteVideoNoFrames => 'El video remoto está adjunto, pero no se renderizan fotogramas';

  @override
  String get callMinimize => 'Minimizar';

  @override
  String get callStatusCalling => 'Llamando...';

  @override
  String get callStatusRingingRemote => 'Sonando…';

  @override
  String get callStatusIncoming => 'Entrante...';

  @override
  String get callStatusConnecting => 'Conectando...';

  @override
  String get callStatusReconnecting => 'Reconectando...';

  @override
  String get callStatusEnded => 'Finalizada';

  @override
  String get callVideoCall => 'Videollamada';

  @override
  String get callControlMute => 'Silenciar';

  @override
  String get callControlSpeaker => 'Altavoz';

  @override
  String get callControlCamera => 'Cámara';

  @override
  String get callControlFlip => 'Cambiar';

  @override
  String get callControlStop => 'Detener';

  @override
  String get callControlShare => 'Compartir';

  @override
  String get callControlEnd => 'Finalizar';

  @override
  String get contactActionGeneric => 'No se pudo completar la acción. Inténtalo de nuevo.';

  @override
  String get notificationTitleRoom => 'Sala';

  @override
  String get notificationTitleRequest => 'Solicitud';

  @override
  String get notificationTitleChat => 'Chat';

  @override
  String get notificationBodyNewMessage => 'Nuevo mensaje';

  @override
  String get contactLookupUnavailable => 'La búsqueda no está disponible ahora. Inténtalo de nuevo en un momento.';

  @override
  String addContactFailed(Object error) {
    return 'No se pudo añadir el contacto: $error';
  }

  @override
  String deleteContactsConfirmTitle(Object count) {
    return '¿Eliminar $count contacto(s)?';
  }

  @override
  String get deleteContactsConfirmBody => 'Los chats no se eliminan.';

  @override
  String get privacyTitle => 'Privacidad';

  @override
  String get blockedUsersSubtitle => 'Los usuarios bloqueados no pueden entregarte mensajes (aplicado por el servidor).';

  @override
  String get noBlockedUsers => 'No hay usuarios bloqueados';

  @override
  String unblockFailed(Object error) {
    return 'No se pudo desbloquear: $error';
  }

  @override
  String get diagIdentity => 'Identidad';

  @override
  String get diagEndpoints => 'Endpoints';

  @override
  String get diagServerBinding => 'Vinculación del servidor';

  @override
  String get diagMismatch => 'No coincide: el perfil pertenece a otro servidor. Usa Ajustes → Restablecer perfil.';

  @override
  String get diagStatus => 'Estado';

  @override
  String get diagTimestamps => 'Marcas de tiempo';

  @override
  String get diagTips => 'Consejos';

  @override
  String get diagTipsBody => 'Si los mensajes fallan con \"profile not found\":\n1) Asegúrate de que ambos teléfonos usen el mismo APK/servidor\n2) Vuelve a añadir el contacto escaneando el QR\n3) Si cambiaron los endpoints, usa Restablecer perfil\n';

  @override
  String get secretlyUser => 'Usuario de Secretly';

  @override
  String get onlineStatus => 'en línea';

  @override
  String get edit => 'Editar';

  @override
  String get removePhoto => 'Eliminar foto';

  @override
  String get profileSectionTitle => 'Perfil';

  @override
  String get myNicknameLabel => 'Mi apodo';

  @override
  String get myNicknameHint => 'p. ej., Alex';

  @override
  String get includeNicknameInQr => 'Incluir mi apodo en mi QR';

  @override
  String get includeNicknameInQrSubtitle => 'Desactivado de forma predeterminada por privacidad. Si se activa, quienes escaneen pueden asignarte un nombre automáticamente.';

  @override
  String verifyTitle(Object title) {
    return 'Verificar: $title';
  }

  @override
  String get scanVerifyQrTitle => 'Escanear QR de verificación';

  @override
  String qrBelongsAnotherServer(Object server) {
    return 'El QR pertenece a otro servidor: $server';
  }

  @override
  String get qrSecretlyIdMismatch => 'El Secretly ID del QR no coincide con este contacto';

  @override
  String get qrMissingDeviceKeyInfo => 'El QR no incluye información del dispositivo/clave';

  @override
  String get deviceNotCachedTapRefresh => 'El dispositivo no está en caché. Toca Actualizar primero.';

  @override
  String get identityKeyMismatch => 'La identity key no coincide. No verifiques.';

  @override
  String get verifiedSuccess => 'Verificado ✅';

  @override
  String get refreshKeys => 'Actualizar Keys';

  @override
  String get keysOfflineCannotFetch => 'El servicio Keys está sin conexión. No se pueden obtener las claves del contacto ahora.';

  @override
  String get devicesLabel => 'Dispositivos';

  @override
  String get noDeviceKeysCachedYet => 'Aún no hay claves de dispositivos en caché.';

  @override
  String deviceTitle(Object deviceId) {
    return 'Dispositivo $deviceId';
  }

  @override
  String deviceFpStatus(Object fp, Object status) {
    return 'fp: $fp\n$status';
  }

  @override
  String get verifiedLower => 'verificado';

  @override
  String get unverifiedLower => 'sin verificar';

  @override
  String get keysOfflineIdTemporary => 'El servicio Keys está sin conexión. El ID puede ser temporal en modo de desarrollo.';

  @override
  String get serverKeysLabel => 'Servidor (Keys)';

  @override
  String get nicknameLabel => 'Apodo';

  @override
  String get identityFingerprintLabel => 'Huella de identidad';

  @override
  String get scanToAddVerifyContact => 'Escanea para añadir/verificar este contacto';

  @override
  String get mySecretlyId => 'Mi Secretly ID';

  @override
  String get deviceId => 'ID de dispositivo';

  @override
  String get recoveryKit => 'Recovery Kit';

  @override
  String get safeBackupTitle => 'Safe Backup';

  @override
  String get safeBackupSubtitle => 'Safe Backup cifrado almacenado en el servidor';

  @override
  String get safeBackupIntro => 'Crea una copia cifrada localmente o en el servidor. Podrás restaurarla más tarde desde un archivo o un Secretly ID.';

  @override
  String get safeBackupUploadNow => 'Subir copia ahora';

  @override
  String get safeBackupRestoreFromServer => 'Restaurar desde el servidor';

  @override
  String get safeBackupRestoreTitle => 'Restaurar desde copia del servidor';

  @override
  String get safeBackupRestoreConfirmTitle => '¿Restaurar cuenta?';

  @override
  String get safeBackupRestoreConfirmBody => 'Esto eliminará los chats/contactos locales de este dispositivo y restaurará la cuenta desde la copia seleccionada. La app se reiniciará automáticamente.';

  @override
  String get safeBackupUploaded => 'Copia subida';

  @override
  String get safeBackupUploadFailed => 'No se pudo subir la copia';

  @override
  String safeBackupUploadFailedWithError(Object error) {
    return 'No se pudo subir la copia: $error';
  }

  @override
  String get safeBackupNotFound => 'No se encontró una copia en el servidor para este Secretly ID';

  @override
  String get exportRecoveryKit => 'Exportar Recovery Kit';

  @override
  String get exportRecoveryKitSubtitle => 'QR cifrado para recuperación de cuenta';

  @override
  String get restoreRecoveryKit => 'Restaurar desde Recovery Kit';

  @override
  String get restoreRecoveryKitSubtitle => 'Borra los datos locales y restaura este Secretly ID';

  @override
  String get recoveryPasswordTitle => 'Contraseña de Recovery Kit';

  @override
  String get password => 'Contraseña';

  @override
  String get confirmPassword => 'Confirmar contraseña';

  @override
  String get export => 'Exportar';

  @override
  String get scanQr => 'Escanear QR';

  @override
  String get invalidRecoveryKit => 'Recovery Kit no válido';

  @override
  String get wrongPassword => 'Contraseña incorrecta';

  @override
  String get restoreConfirmTitle => '¿Restaurar cuenta?';

  @override
  String get restoreConfirmBody => 'Esto eliminará los chats/contactos locales de este dispositivo y restaurará la cuenta desde el Recovery Kit.';

  @override
  String get restore => 'Restaurar';

  @override
  String get darkTheme => 'Tema oscuro';

  @override
  String get darkThemeSubtitle => 'Usar el mismo tono de acento en modo oscuro.';

  @override
  String get blockUnverified => 'Bloquear envío a contactos sin verificar';

  @override
  String get blockUnverifiedSubtitle => 'Modo estricto: en chats individuales, enviar solo a contactos cuyas claves hayas comprobado tú mismo. No se aplica a los grupos.';

  @override
  String get blockedUsers => 'Usuarios bloqueados';

  @override
  String get resetProfile => 'Restablecer perfil';

  @override
  String get resetProfileSubtitle => 'Corrige la discrepancia de servidor/cuenta creando un nuevo Secretly ID';

  @override
  String get resetProfileDialogTitle => '¿Restablecer perfil?';

  @override
  String get resetProfileDialogBody => 'Esto eliminará chats/contactos/solicitudes locales de este dispositivo y creará un nuevo Secretly ID.\n\nÚsalo si cambiaste de APK/servidor y los mensajes empezaron a fallar.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get ok => 'OK';

  @override
  String get add => 'Añadir';

  @override
  String get delete => 'Eliminar';

  @override
  String get clear => 'Borrar';

  @override
  String get block => 'Bloquear';

  @override
  String get unblock => 'Desbloquear';

  @override
  String get accept => 'Aceptar';

  @override
  String get verify => 'Verificar';

  @override
  String get menu => 'Menú';

  @override
  String get search => 'Buscar';

  @override
  String get queryLabel => 'Consulta';

  @override
  String get messageHint => 'Mensaje';

  @override
  String get notificationActionMarkRead => 'Marcar como leído';

  @override
  String get addCaption => 'Añadir un título';

  @override
  String get uploadCanceled => 'Carga cancelada';

  @override
  String get attachmentFinalizeTimeout => 'La red es inestable: la carga terminó, pero expiró la confirmación de envío. Inténtalo de nuevo.';

  @override
  String get attachmentTransferUnavailable => 'No se pudo transferir el adjunto ahora. Revisa internet/servidor e inténtalo de nuevo.';

  @override
  String get startupRetry => 'Reintentar';

  @override
  String get onboardingBackupLater => 'La copia de seguridad aún no está activada: tu perfil todavía se está creando. Actívala más tarde en Ajustes.';

  @override
  String get keepMediaTitle => 'Guardar multimedia en el dispositivo';

  @override
  String get keepMediaForever => 'Siempre';

  @override
  String get keepMediaMonth => '1 mes';

  @override
  String get keepMediaWeek => '1 semana';

  @override
  String get keepMediaHint => 'Las fotos, vídeos y archivos descargados más antiguos se eliminan del teléfono. Los mensajes se quedan; lo que ya no está en el servidor (más de 7 días) y lo que enviaste se elimina para siempre.';

  @override
  String get chatMediaTitle => 'Multimedia por chat';

  @override
  String get chatMediaShow => 'Calcular por chat';

  @override
  String chatMediaFilesCount(int count) {
    return '$count archivos';
  }

  @override
  String get chatMediaDeleteTitle => '¿Eliminar la multimedia del chat?';

  @override
  String get chatMediaDeleteBody => 'Las fotos, vídeos y archivos descargados de este chat se eliminarán del teléfono; los mensajes se quedan. Lo que siga en el servidor (hasta 7 días) se podrá volver a descargar; el resto —lo que enviaste y lo más antiguo— se eliminará para siempre.';

  @override
  String get chatMediaDeleteConfirm => 'Eliminar';

  @override
  String get chatMediaEmpty => 'No hay multimedia descargada en los chats';

  @override
  String galleryShowMore(int count) {
    return 'Mostrar más (quedan $count)';
  }

  @override
  String get autoDownloadCellularTitle => 'Descarga automática con datos móviles';

  @override
  String get autoDownloadEverything => 'Todo';

  @override
  String get autoDownloadUpTo15Mb => 'Fotos, vídeos y archivos de hasta 15 MB';

  @override
  String get autoDownloadPhotosOnly => 'Solo fotos';

  @override
  String get autoDownloadNothing => 'Nada salvo mensajes de voz';

  @override
  String get autoDownloadHint => 'Con Wi-Fi se descarga todo. Lo pospuesto se descargará al conectarte a Wi-Fi o cuando lo abras. Los archivos se guardan en el servidor 7 días.';

  @override
  String get uploadNotSentTapToRetry => 'No enviado: toca para reintentar';

  @override
  String get uploadRetry => 'Reintentar';

  @override
  String get attachmentExpiredOnServer => 'El archivo ya no está en el servidor: se guarda 7 días.';

  @override
  String get attachmentServerRejectedSize => 'El archivo es demasiado grande para el servidor. Envía uno más pequeño o divídelo.';

  @override
  String get attachmentServerStorageFull => 'El servidor tiene poco espacio ahora mismo. Inténtalo más tarde.';

  @override
  String get attachmentUploadQuotaExceeded => 'Has alcanzado el límite de almacenamiento de archivos. Los archivos se guardan 7 días: inténtalo más tarde.';

  @override
  String get attachmentSendUnavailable => 'El envío de adjuntos aún no está listo. Inténtalo de nuevo.';

  @override
  String get attachmentContactSyncPending => 'Esperando la sincronización de identidad del contacto. Pídele al contacto que envíe un mensaje más e inténtalo de nuevo.';

  @override
  String get attachmentContactBlocked => 'Este contacto está bloqueado.';

  @override
  String get attachmentRecipientNotFound => 'No se encontró el perfil del destinatario en este servidor. Revisa el Secretly ID y asegúrate de que ambos dispositivos usen el mismo servidor.';

  @override
  String get attachmentRecipientNoDevices => 'El destinatario aún no tiene dispositivos registrados. Pídele que abra Secretly e inténtalo de nuevo.';

  @override
  String get attachmentNoDeliverableDevices => 'No se pudo entregar el adjunto a ningún dispositivo del destinatario. Inténtalo de nuevo.';

  @override
  String get attachmentActionGeneric => 'No se pudo enviar el adjunto. Inténtalo de nuevo.';

  @override
  String get send => 'Enviar';

  @override
  String get attach => 'Adjuntar';

  @override
  String get photo => 'Foto';

  @override
  String get video => 'Video';

  @override
  String get file => 'Archivo';

  @override
  String get music => 'Música';

  @override
  String get attachment => 'Adjunto';

  @override
  String get downloading => 'Descargando…';

  @override
  String downloadFailed(Object error) {
    return 'Falló la descarga: $error';
  }

  @override
  String savedTo(Object path) {
    return 'Guardado en: $path';
  }

  @override
  String get noMessagesYet => 'Aún no hay mensajes';

  @override
  String get decrypting => 'Descifrando…';

  @override
  String get uploading => 'Subiendo…';

  @override
  String get uploadTimedOut => 'La carga agotó el tiempo de espera. Revisa internet/servidor e inténtalo de nuevo.';

  @override
  String uploadingBytes(Object sent, Object total) {
    return 'Subidos $sent / $total bytes';
  }

  @override
  String get requestsInfo => 'Este chat está en Solicitudes. Acepta para responder o bloquea para ignorarlo.';

  @override
  String get verifyRequired => 'Verificación requerida';

  @override
  String get verifyContact => 'Verificar contacto';

  @override
  String get muteNotifications => 'Silenciar notificaciones';

  @override
  String get unmuteNotifications => 'Activar notificaciones';

  @override
  String get setContactPhoto => 'Establecer foto del contacto';

  @override
  String get removeContactPhoto => 'Eliminar foto del contacto';

  @override
  String get blockUser => 'Bloquear usuario';

  @override
  String get unblockUser => 'Desbloquear usuario';

  @override
  String get deleteChat => 'Eliminar chat';

  @override
  String get missingRecipient => 'Falta el destinatario';

  @override
  String get contactNotVerified => 'El código de seguridad cambió. Compruébalo para seguir escribiendo.';

  @override
  String get safetyNumberChangedTitle => 'El código de seguridad cambió';

  @override
  String get safetyNumberChangedBody => 'Ya habías comprobado el código de este contacto. Ahora sus claves son nuevas: suele ocurrir tras reinstalar la app o cambiar de teléfono. El chat sigue cifrado en cualquier caso. Compara el código otra vez si quieres asegurarte de que sigue siendo esa persona.';

  @override
  String get safetyNumberStrictBody => 'Tienes activado «Bloquear envío a no verificados». Compara el código de este contacto para enviarle mensajes.';

  @override
  String get sendAnyway => 'Enviar de todos modos';

  @override
  String get alsoDeleteChat => 'Eliminar también el chat';

  @override
  String get unblockUserConfirmTitle => '¿Desbloquear usuario?';

  @override
  String get blockUserConfirmTitle => '¿Bloquear usuario?';

  @override
  String get deleteChatConfirmTitle => '¿Eliminar chat?';

  @override
  String get deleteChatConfirmBody => 'Esto elimina el chat solo de este dispositivo.';

  @override
  String attachFailed(Object error) {
    return 'No se pudo adjuntar: $error';
  }

  @override
  String sendFailed(Object error) {
    return 'No se pudo enviar: $error';
  }

  @override
  String actionFailed(Object error) {
    return 'La acción falló: $error';
  }

  @override
  String get roomPolicyNotMember => 'Ya no participas en esta sala.';

  @override
  String get roomPolicyAdminsOnly => 'Solo propietarios y administradores de la sala pueden hacer eso.';

  @override
  String get roomPolicyTextMessagesDisabled => 'Tu rol no puede enviar mensajes de texto en esta sala.';

  @override
  String get roomPolicyMediaDisabled => 'Tu rol no puede enviar contenido multimedia en esta sala.';

  @override
  String get roomPolicyReactionsDisabled => 'Las reacciones están desactivadas en esta sala.';

  @override
  String get roomPolicyReactionNotAllowed => 'Esta reacción no está permitida en esta sala.';

  @override
  String get roomPolicyPinDenied => 'Solo los administradores pueden fijar mensajes en esta sala.';

  @override
  String get roomPolicyAddMembersDenied => 'Solo los administradores pueden añadir participantes a esta sala.';

  @override
  String get roomPolicyChangeInfoDenied => 'Solo los administradores pueden cambiar el perfil del grupo.';

  @override
  String roomPolicySlowMode(Object seconds) {
    return 'El modo lento está activado. Inténtalo de nuevo en $seconds s.';
  }

  @override
  String get noMatches => 'No hay coincidencias';

  @override
  String attachmentTooLarge(Object mb) {
    return 'El adjunto es demasiado grande ($mb MB).';
  }

  @override
  String get attachmentFileMissing => 'El archivo ya no está disponible.';

  @override
  String foundPrefix(Object hit) {
    return 'Encontrado: $hit';
  }

  @override
  String get contactDetailsChat => 'Chat';

  @override
  String get contactDetailsSound => 'Sonido';

  @override
  String get contactDetailsCall => 'Llamada';

  @override
  String get contactDetailsVideo => 'Video';

  @override
  String get contactDetailsUsernameLabel => 'Nombre de usuario';

  @override
  String get contactDetailsAddToContacts => 'Añadir a contactos';

  @override
  String get contactDetailsMediaTab => 'Multimedia';

  @override
  String get contactDetailsFilesTab => 'Archivos';

  @override
  String get contactDetailsNoMedia => 'No hay multimedia';

  @override
  String get contactDetailsNoFiles => 'No hay archivos';

  @override
  String get contactDetailsStatusRecently => 'visto recientemente';

  @override
  String contactDetailsStatusAt(Object time) {
    return 'visto a las $time';
  }

  @override
  String get contactDetailsAutoDelete => 'Eliminación automática';

  @override
  String get contactDetailsShareContact => 'Compartir contacto';

  @override
  String get contactDetailsEditContact => 'Editar contacto';

  @override
  String get contactDetailsDeleteContact => 'Eliminar contacto';

  @override
  String get contactDetailsSendGift => 'Enviar regalo';

  @override
  String get contactDetailsStartSecretChat => 'Iniciar chat secreto';

  @override
  String get contactDetailsCreateShortcut => 'Crear acceso directo';

  @override
  String get contactDetailsNameLabel => 'Nombre';

  @override
  String get contactDetailsSave => 'Guardar';

  @override
  String get contactDetailsDeleteConfirmTitle => '¿Eliminar contacto?';

  @override
  String get contactAutoDeleteOff => 'Desactivado';

  @override
  String get contactAutoDelete1Day => '24 horas';

  @override
  String get contactAutoDelete7Days => '7 días';

  @override
  String get contactAutoDelete30Days => '30 días';

  @override
  String get contactEditTitle => 'Editar contacto';

  @override
  String get contactEditDone => 'LISTO';

  @override
  String get contactEditNameLabel => 'Nombre';

  @override
  String get contactEditAssignEmoji => 'Asignar emoji';

  @override
  String get contactEditClearEmoji => 'Borrar emoji';

  @override
  String get contactEditSetPhoto => 'Establecer foto';

  @override
  String get chatMenuReply => 'Responder';

  @override
  String get chatMenuCopy => 'Copiar';

  @override
  String get chatMenuForward => 'Reenviar';

  @override
  String get chatMenuPin => 'Fijar';

  @override
  String get chatMenuDelete => 'Eliminar';

  @override
  String get reset => 'Restablecer';

  @override
  String get diagnostics => 'Diagnóstico';

  @override
  String get diagnosticsSubtitle => 'Estado, vinculación, marcas de tiempo';

  @override
  String get sendLater => 'Enviar más tarde';

  @override
  String get sendSilently => 'Enviar sin sonido';

  @override
  String scheduledSendToday(Object time) {
    return 'Enviar hoy a las $time';
  }

  @override
  String scheduledSendOn(Object date, Object time) {
    return 'Enviar el $date a las $time';
  }

  @override
  String get repeatNever => 'Nunca';

  @override
  String get repeat => 'Repetir';

  @override
  String get onboardingBackTooltip => 'Atrás';

  @override
  String get onboardingWelcomeTitle => '¡Bienvenido!';

  @override
  String get onboardingWelcomeSubtitle => 'Un mensajero de nueva generación.\nPrivacidad desde el diseño.';

  @override
  String get onboardingCreateAccount => 'Crear cuenta nueva';

  @override
  String get onboardingAlreadyHaveAccount => 'Ya tengo una cuenta';

  @override
  String get onboardingFeatureE2eTitle => 'Cifrado E2E';

  @override
  String get onboardingFeatureE2eBody => 'Los mensajes se cifran en tu dispositivo. Solo tú tienes las claves.';

  @override
  String get onboardingFeaturePrivacyTitle => 'Sin datos personales';

  @override
  String get onboardingFeaturePrivacyBody => 'Sin número de teléfono. Sin vinculación a datos personales.';

  @override
  String get onboardingFeatureRelayTitle => 'El servidor no lee';

  @override
  String get onboardingFeatureRelayBody => 'El servidor solo transmite mensajes cifrados y los borra tras entregarlos.';

  @override
  String get onboardingProfileTitle => 'Tu perfil';

  @override
  String get onboardingProfileSubtitle => 'Cómo te verán otros usuarios';

  @override
  String get onboardingProfileNameSection => 'Nombre del perfil';

  @override
  String get onboardingProfileNameHint => 'Tu nombre o seudónimo';

  @override
  String get onboardingNotificationsSection => 'Notificaciones';

  @override
  String get onboardingMessageNotificationsTitle => 'Notificaciones de mensajes';

  @override
  String get onboardingMessageNotificationsSubtitle => 'Recibir notificaciones push de Secretly';

  @override
  String get onboardingIncomingCallsTitle => 'Llamadas entrantes';

  @override
  String get onboardingIncomingCallsSubtitle => 'Aceptar llamadas de contactos';

  @override
  String get continueAction => 'Continuar';

  @override
  String get onboardingBackupSaveFailed => 'No se pudieron guardar los ajustes de copia de seguridad';

  @override
  String get backupPasswordRequirements => 'Usa al menos 8 caracteres ASCII, una letra mayúscula y un carácter especial. Sin espacios al inicio ni al final.';

  @override
  String backupPasswordTooShort(Object minLength) {
    return 'La contraseña debe tener al menos $minLength caracteres.';
  }

  @override
  String backupPasswordTooLong(Object maxLength) {
    return 'La contraseña no debe superar $maxLength caracteres.';
  }

  @override
  String get backupPasswordNonAscii => 'Usa solo letras latinas, dígitos y símbolos ASCII.';

  @override
  String get backupPasswordOuterWhitespace => 'Quita los espacios al inicio o al final de la contraseña.';

  @override
  String get backupPasswordMissingUppercase => 'Añade al menos una letra mayúscula A-Z.';

  @override
  String get backupPasswordMissingSpecial => 'Añade al menos un carácter especial, como !, # o ?.';

  @override
  String get onboardingBackupPasswordTitle => 'Contraseña de la copia de seguridad';

  @override
  String get onboardingPasswordsDoNotMatch => 'Las contraseñas no coinciden';

  @override
  String get onboardingBackupTitle => 'Copias de seguridad';

  @override
  String get onboardingBackupSubtitle => 'Protege tus chats contra la pérdida de datos.\nIncluso al cambiar de dispositivo.';

  @override
  String get onboardingAutoBackupSection => 'Copia automática';

  @override
  String get onboardingAutoBackupTitle => 'Copia automática';

  @override
  String get onboardingAutoBackupSubtitle => 'Guardar automáticamente una copia de seguridad';

  @override
  String get onboardingStorageTypeSection => 'Tipo de almacenamiento';

  @override
  String get onboardingBackupMediaTitle => 'Incluir multimedia';

  @override
  String get onboardingBackupMediaSubtitle => 'Fotos, videos, archivos y avatares se incluyen solo en copias locales';

  @override
  String get onboardingFrequencySection => 'Frecuencia';

  @override
  String get onboardingEnterSecretly => 'Entrar en Secretly';

  @override
  String get onboardingSkipBackup => 'Omitir configuración de copia';

  @override
  String get onboardingSecretlyIdCopied => 'Secretly ID copiado';

  @override
  String get onboardingRegistrationCompleteTitle => 'Registro completado';

  @override
  String get onboardingRegistrationCompleteSubtitle => 'Guarda ahora tu Secretly ID. Lo necesitarás para restaurar tu cuenta y la copia de seguridad en un dispositivo nuevo.';

  @override
  String get onboardingYourSecretlyId => 'Tu Secretly ID';

  @override
  String get onboardingCopyId => 'Copiar ID';

  @override
  String get onboardingRecoveryWarning => 'Sin tu Secretly ID y la contraseña de la copia, no será posible restaurar la copia del servidor. Guarda el ID en un lugar seguro y no olvides la contraseña.';

  @override
  String get onboardingStorageCloud => 'Nube';

  @override
  String get onboardingStorageCloudSubtitle => 'En el servidor de Secretly';

  @override
  String get onboardingStorageLocal => 'Local';

  @override
  String get onboardingStorageLocalSubtitle => 'En este dispositivo';

  @override
  String get onboardingInterval6Hours => '6 horas';

  @override
  String get onboardingInterval12Hours => '12 horas';

  @override
  String get onboardingIntervalEveryDay => 'Cada día';

  @override
  String get onboardingIntervalEvery3Days => 'Cada 3 días';

  @override
  String get onboardingIntervalWeekly => 'Una vez por semana';

  @override
  String get onboardingBackupLocalCandidate => 'Copia local de Secretly';

  @override
  String get onboardingDownloads => 'Descargas';

  @override
  String get onboardingDeviceFolder => 'Carpeta del dispositivo';

  @override
  String get onboardingNoBackupsFound => 'No se encontraron copias en este dispositivo';

  @override
  String get onboardingFoundBackups => 'Copias encontradas';

  @override
  String get onboardingNoBackupsFoundBody => 'Secretly revisó las copias locales de la app y la carpeta Descargas. Si el archivo está en otro lugar, elígelo manualmente.';

  @override
  String get chooseManually => 'Elegir manualmente';

  @override
  String get onboardingChooseBackupFileTitle => 'Elige un archivo de copia de Secretly';

  @override
  String get onboardingReadBackupFailed => 'No se pudo leer el archivo de copia';

  @override
  String get onboardingServerBackupNotFound => 'No se encontró una copia en el servidor';

  @override
  String get onboardingRestoreThisBackupTitle => '¿Restaurar esta copia?';

  @override
  String get onboardingRestoreThisBackupBody => 'Los datos locales actuales de este dispositivo serán reemplazados.';

  @override
  String onboardingSecretlyIdSummary(Object profileId) {
    return 'Secretly ID: $profileId';
  }

  @override
  String onboardingContactsSummary(Object count) {
    return 'Contactos: $count';
  }

  @override
  String onboardingMessagesSummary(Object count) {
    return 'Mensajes: $count';
  }

  @override
  String onboardingChatsSummary(Object count) {
    return 'Chats: $count';
  }

  @override
  String onboardingMediaFilesSummary(Object count) {
    return 'Archivos multimedia: $count';
  }

  @override
  String get onboardingBrokenBackup => 'Archivo de copia dañado o no válido';

  @override
  String get onboardingRestoreFailed => 'La restauración falló. Inténtalo de nuevo.';

  @override
  String get onboardingRestoreLoginTitle => 'Iniciar sesión en tu cuenta';

  @override
  String get onboardingRestoreLoginSubtitle => 'Restaura chats y ajustes\ndesde una copia creada anteriormente.';

  @override
  String get onboardingRestoreMediaSubtitle => 'Para futuras copias locales: fotos, videos, archivos y avatares se añadirán solo si esto está activado.';

  @override
  String get onboardingRestoreFromCloudTitle => 'Desde la nube de Secretly';

  @override
  String get onboardingRestoreFromCloudSubtitle => 'Introduce tu Secretly ID y la contraseña de copia; los datos se descargarán del servidor';

  @override
  String get onboardingRestoreFromDeviceTitle => 'Buscar copia en este dispositivo';

  @override
  String get onboardingRestoreFromDeviceSubtitle => 'Secretly revisará automáticamente las copias locales y Descargas';

  @override
  String get onboardingRestoring => 'Restaurando...';

  @override
  String get onboardingRestoreFromServerTitle => 'Restaurar desde servidor';

  @override
  String get callRecordOutgoingVideoCall => 'Videollamada saliente';

  @override
  String get callRecordOutgoingCall => 'Llamada saliente';

  @override
  String get callRecordIncomingVideoCall => 'Videollamada entrante';

  @override
  String get callRecordIncomingCall => 'Llamada entrante';

  @override
  String get callRecordMissedCall => 'Llamada perdida';

  @override
  String get callRecordDeclinedCall => 'Llamada rechazada';

  @override
  String get callRecordBusy => 'Ocupado';

  @override
  String get callRecordFailed => 'Error de llamada';

  @override
  String get callRecordCanceled => 'Llamada cancelada';

  @override
  String get callRecordNoAnswer => 'Sin respuesta';

  @override
  String get callRecordOngoing => 'Llamada en curso';

  @override
  String get safeBackupInvalidBackup => 'Copia de seguridad de Secretly no válida';

  @override
  String get recoveryKitPrepareFailed => 'No se pudo preparar un Recovery Kit en este dispositivo.';

  @override
  String safeBackupPreviewProfileId(String profileId) {
    return 'ID de Secretly: $profileId';
  }

  @override
  String safeBackupPreviewContacts(int count) {
    return 'Contactos: $count';
  }

  @override
  String safeBackupPreviewServer(String server) {
    return 'Servidor: $server';
  }

  @override
  String get safeBackupPreviewTitle => 'Vista previa de la copia:';

  @override
  String get safeBackupSavedToFiles => 'Copia de seguridad guardada';

  @override
  String get safeBackupExportCanceled => 'Exportación de copia cancelada';

  @override
  String safeBackupExportFailed(Object error) {
    return 'No se pudo exportar la copia: $error';
  }

  @override
  String get safeBackupCreateDialogTitle => 'Crear copia';

  @override
  String get safeBackupServerDestination => 'Copia en servidor';

  @override
  String get safeBackupLocalDestination => 'Copia local';

  @override
  String get safeBackupRestoreDialogTitle => 'Restaurar copia';

  @override
  String get safeBackupRestoreFromDevice => 'Restaurar desde el dispositivo';

  @override
  String get safeBackupDownloadsLocation => 'Descargas';

  @override
  String get safeBackupDeviceFolderLocation => 'Carpeta del dispositivo';

  @override
  String get safeBackupChooseManualHint => 'Secretly comprobó automáticamente las copias locales de la app y Descargas. Si el archivo está en otro lugar, puedes elegirlo manualmente.';

  @override
  String get safeBackupChooseManually => 'Elegir manualmente';

  @override
  String safeBackupReadFileFailed(Object error) {
    return 'No se pudo leer el archivo de copia: $error';
  }

  @override
  String get safeBackupFrequencyTitle => 'Frecuencia de guardado';

  @override
  String get saveAction => 'Guardar';

  @override
  String get safeBackupEnableAutoTitle => 'Activar copia automática';

  @override
  String get safeBackupEnableAutoSubtitle => 'Se ejecuta en la app cuando hay conexión; se cifra con tu contraseña';

  @override
  String get safeBackupUploadToServer => 'Subir al servidor';

  @override
  String get safeBackupSaveOnDevice => 'Guardar en este dispositivo';

  @override
  String get safeBackupPasswordConfigured => 'Contraseña de copia automática: configurada';

  @override
  String get safeBackupPasswordNotSet => 'Contraseña de copia automática: no definida';

  @override
  String get safeBackupPasswordSaved => 'Contraseña de copia automática guardada';

  @override
  String genericFailed(Object error) {
    return 'Error: $error';
  }

  @override
  String get safeBackupSetPassword => 'Definir contraseña';

  @override
  String get safeBackupPasswordRemoved => 'Contraseña de copia automática eliminada';

  @override
  String get safeBackupClearPassword => 'Borrar contraseña';

  @override
  String get safeBackupRunRequested => 'Copia automática iniciada';

  @override
  String get safeBackupRunNow => 'Ejecutar copia automática ahora';

  @override
  String safeBackupLastAutoBackup(String time) {
    return 'Última copia automática: $time';
  }

  @override
  String get safeBackupLastAutoBackupNever => 'Última copia automática: nunca';

  @override
  String safeBackupLastDeviceBackup(String time) {
    return 'Última copia del dispositivo: $time';
  }

  @override
  String safeBackupLastAutoBackupError(Object error) {
    return 'Error de copia automática: $error';
  }

  @override
  String get securityScopeAppObject => 'la app';

  @override
  String get securityScopePersonalObject => 'chats personales';

  @override
  String get securityUnlockAppTitle => 'Desbloquea la app';

  @override
  String get securityUnlockPersonalTitle => 'Desbloquea los chats personales';

  @override
  String get securityUnlockFingerprintAutoSubtitle => 'El desbloqueo con huella se inicia automáticamente. Si hace falta, puedes usar tu contraseña abajo.';

  @override
  String get securityUnlockBiometricPatternAutoSubtitle => 'La biometría nativa se inicia primero automáticamente. Si hace falta, puedes usar tu patrón abajo.';

  @override
  String get securityUnlockNativeSubtitle => 'Confirma el acceso con la autenticación nativa del dispositivo.';

  @override
  String securityUnlockPasswordSubtitle(String scopeName) {
    return 'Introduce tu contraseña para abrir $scopeName.';
  }

  @override
  String securityUnlockPatternSubtitle(String scopeName) {
    return 'Dibuja tu patrón para acceder a $scopeName.';
  }

  @override
  String get securityUnlockBiometricSubtitle => 'Confirma tu identidad con la autenticación nativa del dispositivo.';

  @override
  String get securityUnlockAppBiometricReason => 'Autentícate para desbloquear la app';

  @override
  String get securityUnlockPersonalBiometricReason => 'Autentícate para abrir los chats personales';

  @override
  String get securityUnlockPasswordMismatch => 'La contraseña no coincide. Inténtalo de nuevo.';

  @override
  String get securityUnlockPatternMismatch => 'El patrón no coincide.';

  @override
  String get securityUnlockNativeIncomplete => 'La autenticación nativa no se completó.';

  @override
  String get securityPasswordContinueHint => 'Introduce tu contraseña para continuar';

  @override
  String get securityUseFingerprint => 'Usar huella';

  @override
  String get securityUsePassword => 'Usar contraseña';

  @override
  String get securityClearPattern => 'Borrar patrón';

  @override
  String get securityConnectFourDots => 'Conecta al menos 4 puntos.';

  @override
  String get securityPasswordMinFourChars => 'Usa al menos 4 caracteres.';

  @override
  String get securityPasswordsMismatchFull => 'Las contraseñas no coinciden.';

  @override
  String securityPasswordSetupTitle(String scopeName) {
    return 'Contraseña para $scopeName';
  }

  @override
  String get securityPasswordSetupDescription => 'La contraseña se guarda solo en el almacén seguro del dispositivo.';

  @override
  String get securityNewPassword => 'Nueva contraseña';

  @override
  String get securityRepeatPassword => 'Repite la contraseña';

  @override
  String get securitySavePassword => 'Guardar contraseña';

  @override
  String get securityPatternSetupInstruction => 'Dibuja un patrón con al menos 4 puntos.';

  @override
  String get securityPatternSetupRepeat => 'Repite el patrón para confirmarlo.';

  @override
  String get securityPatternMinFourDots => 'Usa al menos 4 puntos.';

  @override
  String get securityPatternMismatchStartOver => 'Los patrones no coinciden. Empieza de nuevo.';

  @override
  String securityPatternSetupTitle(String scopeName) {
    return 'Patrón para $scopeName';
  }

  @override
  String get securityStartOver => 'Empezar de nuevo';

  @override
  String get securityTitle => 'Seguridad';

  @override
  String get securityNativeAuthentication => 'Autenticación nativa';

  @override
  String get securityReady => 'Listo';

  @override
  String get securityUnavailable => 'No disponible';

  @override
  String get securityNativeAvailableDescription => 'Se usa para Face ID, huella y autenticación nativa del dispositivo.';

  @override
  String get securityNativeUnavailableDescription => 'La biometría o autenticación nativa no está disponible en este dispositivo ahora mismo.';

  @override
  String get securityAppLockTitle => 'Bloqueo de la app';

  @override
  String get securityAppLockDescription => 'Protege la entrada a la app y puede volver a bloquearla cuando se oculta.';

  @override
  String get securityPersonalChatsTitle => 'Chats personales';

  @override
  String get securityPersonalChatsDescription => 'Protege la sección Personal oculta y la entrada directa a chats personales.';

  @override
  String get securityAuthEnableAppLockReason => 'Autentícate para activar el bloqueo de la app';

  @override
  String get securityAuthChangeSettingsReason => 'Autentícate para cambiar la configuración de seguridad';

  @override
  String get securityAuthProtectPersonalReason => 'Autentícate para proteger los chats personales';

  @override
  String get securityAuthChangePersonalReason => 'Autentícate para cambiar la protección de chats personales';

  @override
  String get securityNativeUnavailableError => 'La autenticación nativa no está disponible en este dispositivo.';

  @override
  String get securityBiometricCancelled => 'Se canceló la confirmación biométrica.';

  @override
  String get securityProtectionMode => 'Modo de protección';

  @override
  String get securityProtectionModeSubtitle => 'Elige cómo se debe proteger el acceso.';

  @override
  String get securityProtectionModeDescription => 'Las contraseñas y patrones se guardan solo como hashes fuertes en secure storage. La biometría usa el aviso nativo del sistema.';

  @override
  String get securityProtectionOff => 'Desactivado';

  @override
  String get securityProtectionOffDescription => 'Acceso sin protección adicional.';

  @override
  String get securityPasswordModeDescription => 'Una contraseña dedicada para desbloquear el acceso.';

  @override
  String get securityPatternModeTitle => 'Patrón';

  @override
  String get securityPatternModeDescription => 'Un patrón de puntos similar al bloqueo de Android.';

  @override
  String get securityNativePromptDescription => 'El aviso nativo de Face ID, huella o autenticación del sistema del dispositivo.';

  @override
  String get securityRelockAfterHidden => 'Volver a bloquear al ocultar la app';

  @override
  String get securityRelockAfterHiddenDescription => 'Si está desactivado, la protección solo vuelve tras reiniciar completamente la app.';

  @override
  String get securityGracePeriod => 'Periodo de espera antes de bloquear';

  @override
  String get securityGraceUnavailable => 'No disponible mientras el bloqueo en segundo plano esté desactivado.';

  @override
  String securityAllowQuickUnlockWith(String method) {
    return 'Permitir desbloqueo rápido con $method';
  }

  @override
  String get securityQuickUnlockSubtitle => 'Mantiene la contraseña o el patrón como método principal de respaldo.';

  @override
  String get securityChangePassword => 'Cambiar contraseña';

  @override
  String get securityChangePattern => 'Cambiar patrón';

  @override
  String get securityChangeCredentialSubtitle => 'La protección actual se actualizará en cuanto se confirme el nuevo secreto.';

  @override
  String get securityProtectionActivated => 'La protección se activó inmediatamente.';

  @override
  String get securityLockNow => 'Bloquear ahora';

  @override
  String get securitySaveChanges => 'Guardar cambios';

  @override
  String get securityGraceImmediately => 'Inmediatamente';

  @override
  String securityGraceAfterSeconds(int seconds) {
    return 'Después de $seconds s';
  }

  @override
  String securityGraceAfterMinutes(int minutes) {
    return 'Después de $minutes min';
  }

  @override
  String get securityStatusLocked => 'Bloqueado';

  @override
  String get securityStatusUnlocked => 'Desbloqueado';

  @override
  String get securityAfterHide => 'Al ocultar';

  @override
  String securityGracePill(int seconds) {
    return 'Espera $seconds s';
  }

  @override
  String get securityNoProtection => 'Sin protección';

  @override
  String get securityNativeBiometrics => 'Biometría nativa';

  @override
  String get securityBiometricFaceFingerprint => 'Face ID / huella';

  @override
  String get securityBiometricFingerprint => 'Huella';

  @override
  String get securityBiometricNativeDeviceAuthentication => 'Autenticación nativa del dispositivo';

  @override
  String get devicesLinkOpenFailed => 'No se pudo abrir el enlace en un navegador.';

  @override
  String get devicesDesktopDescriptionPrefix => 'Puedes iniciar sesión en la ';

  @override
  String get devicesDesktopAppLink => 'app de Secretly para escritorio';

  @override
  String get devicesDesktopDescriptionSuffix => ' usando un código QR.';

  @override
  String get devicesFailureTransportBlocked => 'El transporte está bloqueado para el servidor actual. Usa el mismo servidor en el teléfono y el escritorio e inténtalo de nuevo.';

  @override
  String get devicesFailureIdentityNotServerBacked => 'La identidad de escritorio aún no está respaldada por el servidor. Reinténtalo en unos segundos.';

  @override
  String get devicesFailureProfileUnavailable => 'El perfil de escritorio aún no aparece en el servidor. Mantén la app abierta e inténtalo de nuevo.';

  @override
  String get devicesFailureDeviceUnavailable => 'El dispositivo de escritorio aún no aparece en el servidor. Mantén la app abierta, actualiza el QR e inténtalo de nuevo.';

  @override
  String get devicesFailureCompanionRequired => 'El acceso companion de escritorio no está activado para este perfil. Actívalo en el teléfono principal e inténtalo de nuevo.';

  @override
  String get devicesFailureCompanionLimit => 'El límite de dispositivos de escritorio ya está en uso para este perfil. Elimina un dispositivo antiguo o aumenta los cupos disponibles.';

  @override
  String get devicesFailurePrimaryRequired => 'Primero crea la cuenta principal en un teléfono y luego enlaza el escritorio con QR.';

  @override
  String get devicesFailureInvalidQr => 'Este QR no es un código de autorización de dispositivo.';

  @override
  String get devicesFailureQrExpired => 'El código QR caducó. Genera uno nuevo en el escritorio.';

  @override
  String get devicesFailureServerMismatch => 'Este QR pertenece a otro servidor. Usa el mismo servidor en el teléfono y el escritorio e inténtalo de nuevo.';

  @override
  String get devicesFailureProfileMismatch => 'El paquete de sincronización apunta a otro perfil. Genera un QR nuevo e inténtalo de nuevo.';

  @override
  String get devicesFailureRequestNotFound => 'La solicitud de sincronización de escritorio no se encontró o ya caducó. Genera un QR nuevo.';

  @override
  String get devicesFailureSessionExpired => 'La sesión QR caducó. Genera un QR nuevo e inténtalo de nuevo.';

  @override
  String get devicesFailureSessionValidation => 'Falló la validación de la sesión QR. Genera un QR nuevo e inténtalo de nuevo.';

  @override
  String get devicesFailureStateMismatch => 'El estado de la solicitud de sincronización ya no coincide. Genera un QR nuevo e inténtalo de nuevo.';

  @override
  String get devicesFailureDeviceMismatch => 'El paquete de sincronización apunta a otro dispositivo. Genera un QR nuevo e inténtalo de nuevo.';

  @override
  String get devicesFailureDeclined => 'El inicio de sesión fue rechazado en el teléfono principal. Genera un QR nuevo para reintentarlo.';

  @override
  String get devicesFailureInvalidPayload => 'Paquete de sincronización de escritorio no válido. Genera un QR nuevo e inténtalo de nuevo.';

  @override
  String get devicesFailureInterrupted => 'La sincronización segura se interrumpió antes de completarse. Genera un QR nuevo e inténtalo de nuevo.';

  @override
  String get devicesNewUser => 'Nuevo usuario';

  @override
  String get devicesNewUserDesktopConfirm => '¿Borrar los datos locales y preparar este dispositivo de escritorio para iniciar sesión por QR desde el teléfono principal?';

  @override
  String get devicesNewUserMobileConfirm => '¿Borrar el perfil local actual y registrar un nuevo usuario en este dispositivo?';

  @override
  String get devicesCreateAction => 'Crear';

  @override
  String get devicesScanDeviceQr => 'Escanear QR del dispositivo';

  @override
  String get devicesRequestApproved => 'Solicitud aprobada. Paquete de sincronización enviado al escritorio.';

  @override
  String get devicesRequestDeclined => 'Solicitud rechazada. El escritorio seguirá sin autenticar.';

  @override
  String get devicesApproveSignInTitle => '¿Aprobar inicio de sesión en este dispositivo?';

  @override
  String get devicesConfirmSyncPrimary => 'Confirma la sincronización desde el dispositivo principal (teléfono).';

  @override
  String devicesApprovalDeviceOnly(String name) {
    return 'Dispositivo: $name. La aprobación solo se permite desde el teléfono principal.';
  }

  @override
  String get devicesSyncChats => 'Sincronizar chats';

  @override
  String get devicesSyncSettings => 'Sincronizar ajustes';

  @override
  String get devicesSyncMedia => 'Sincronizar medios';

  @override
  String get devicesDeclineSignIn => 'Rechazar inicio';

  @override
  String get devicesApprove => 'Aprobar';

  @override
  String get devicesTitle => 'Dispositivos';

  @override
  String get devicesConnectDevice => 'Conectar dispositivo';

  @override
  String get devicesPrimaryDeviceTitle => 'Este es el dispositivo principal';

  @override
  String get devicesPrimaryDeviceSubtitle => 'El permiso para sincronizar chats, ajustes y medios solo se concede aquí.';

  @override
  String get devicesQrSessionExpiredNewCode => 'La sesión QR caducó. Genera un código nuevo.';

  @override
  String devicesQrExpiresIn(String time) {
    return 'El QR caduca en $time';
  }

  @override
  String get devicesWaitingQrScan => 'Esperando escaneo QR en el teléfono.';

  @override
  String get devicesQrScannedConfirm => 'QR escaneado. Confirma el inicio en el teléfono.';

  @override
  String get devicesApplyingSecureBundle => 'Aplicando paquete de sincronización segura…';

  @override
  String get devicesAuthorizationFailed => 'Error de autorización. Inténtalo de nuevo.';

  @override
  String get devicesUnauthenticatedChooseAction => 'No estás autenticado. Elige una acción abajo.';

  @override
  String get devicesAuthenticated => 'Dispositivo autenticado.';

  @override
  String get devicesDesktopWebAuthorization => 'Autorización Desktop/Web';

  @override
  String get devicesDesktopModeDescription => 'Elige modo: registrar un nuevo usuario o entrar por QR con aprobación del teléfono.';

  @override
  String get devicesCancelQr => 'Cancelar QR';

  @override
  String get devicesRefreshQr => 'Actualizar QR';

  @override
  String get devicesSignInViaQr => 'Entrar por QR';

  @override
  String get devicesOpenPrimaryInstruction => 'Abre Secretly en el teléfono principal → Ajustes → Dispositivos → Conectar dispositivo.';

  @override
  String get storageSection => 'Almacenamiento';

  @override
  String get storageSectionSubtitle => 'Caché y descargas en este dispositivo';

  @override
  String get storageUsageTitle => 'Uso de almacenamiento';

  @override
  String get storageCategoryMedia => 'Caché de medios';

  @override
  String get storageCategoryVoiceTranscripts => 'Transcripciones de voz';

  @override
  String get storageCategoryVoiceModel => 'Modelo de voz sin conexión';

  @override
  String get storageCategoryStickers => 'Stickers';

  @override
  String get storageCategoryEmoji => 'Emojis animados';

  @override
  String get storageCategoryProfileMedia => 'Mi galería y avatares';

  @override
  String get storageCategoryRecents => 'Archivos recientes';

  @override
  String get storageTotal => 'Total';

  @override
  String get storageCalculating => 'Calculando…';

  @override
  String get storageClearCache => 'Borrar caché';

  @override
  String get storageClearCacheHint => 'Elimina los medios en caché, los avatares de contactos y los emojis animados. Tu galería, stickers y chats se conservan; los medios se vuelven a descargar al verlos.';

  @override
  String get storageClearing => 'Borrando caché…';

  @override
  String get storageClearedToast => 'Caché borrada';

  @override
  String get storageRemoveVoiceModel => 'Eliminar el modelo de voz sin conexión (140 MB)';

  @override
  String get storageRemoveVoiceModelHint => 'Libera el modelo de reconocimiento de voz del dispositivo. Se vuelve a descargar automáticamente la próxima vez que transcribas un mensaje de voz.';

  @override
  String get storageRemoveVoiceModelConfirmTitle => '¿Eliminar el modelo de voz?';

  @override
  String get storageRemoveVoiceModelConfirmBody => 'El modelo de reconocimiento de voz de 140 MB se eliminará del dispositivo. Se vuelve a descargar automáticamente la próxima vez que transcribas un mensaje de voz.';

  @override
  String get storageRemoveVoiceModelConfirm => 'Eliminar';

  @override
  String get storageVoiceModelNotInstalled => 'No hay ningún modelo de voz instalado';

  @override
  String get storageVoiceModelRemovedToast => 'Modelo de voz eliminado';

  @override
  String get backupStateProtected => 'Tu historial está protegido';

  @override
  String get backupStateUnprotected => 'Tu historial no está protegido';

  @override
  String get backupStateFailing => 'Las copias están fallando';

  @override
  String get backupStateStale => 'La copia está desactualizada';

  @override
  String get backupStateNone => 'Aún no hay copia';

  @override
  String backupLastAt(Object time) {
    return 'Última copia: $time';
  }

  @override
  String get backupIntroHint => 'Una copia te permite llevar tus chats a un dispositivo nuevo';

  @override
  String get backupAccessUpgradeTitle => 'Vuelve a guardar la copia';

  @override
  String get backupAccessUpgradeBody => 'Tu copia en el servidor se creó con el formato antiguo: puede descargarla quien conozca el identificador del perfil. El contenido sigue cifrado con tu contraseña, pero una segunda barrera no sobra. Volver a guardarla añade una comprobación de contraseña en el propio servidor.';

  @override
  String get backupAccessUpgradeAction => 'Volver a guardar';

  @override
  String get backupSectionAutomatic => 'Automático';

  @override
  String get backupAutoToggle => 'Copiar automáticamente';

  @override
  String get backupPassword => 'Contraseña';

  @override
  String get backupPasswordSet => 'Definida';

  @override
  String get backupPasswordNotSet => 'Sin definir';

  @override
  String get backupPasswordSaved => 'Contraseña guardada';

  @override
  String get backupWhere => 'Dónde';

  @override
  String get backupHowOften => 'Con qué frecuencia';

  @override
  String get backupIncludeMedia => 'Incluir multimedia';

  @override
  String get backupAutoFooter => 'La copia está cifrada con tu contraseña. Sin ella no se puede restaurar nada: guárdala en un lugar seguro. Los archivos multimedia nunca se suben al servidor.';

  @override
  String get backupNow => 'Copiar ahora';

  @override
  String get backupSectionRestore => 'Restaurar';

  @override
  String get backupRestoreAction => 'Restaurar desde una copia';

  @override
  String get backupRestoreFooter => 'Reemplaza los chats y ajustes de este dispositivo con el contenido de la copia.';

  @override
  String get backupSectionKey => 'Clave de Secretly ID';

  @override
  String get backupKeyShow => 'Mostrar la clave';

  @override
  String get backupKeyRestore => 'Restaurar con una clave';

  @override
  String get backupKeyFooter => 'Restaura solo tu Secretly ID: no contiene chats. Restaurar con una clave borra los datos locales.';

  @override
  String get backupDestServerDevice => 'Servidor y dispositivo';

  @override
  String get backupDestServer => 'Servidor';

  @override
  String get backupDestDevice => 'Dispositivo';

  @override
  String get backupDestNone => 'Sin elegir';

  @override
  String get backupDestServerOnly => 'Solo servidor';

  @override
  String get backupDestDeviceOnly => 'Solo dispositivo';

  @override
  String get backupTileOff => 'Desactivado: tu historial no está protegido';

  @override
  String get backupTilePending => 'Activado, pero aún no se ha ejecutado';

  @override
  String get backupTileFailing => 'No se ejecuta: revísalo';

  @override
  String get backupTileStale => 'Sin actualizar desde hace tiempo';

  @override
  String get backupPasswordChange => 'Cambiar contraseña';

  @override
  String get backupPasswordRemove => 'Eliminar contraseña';

  @override
  String get chatUndecryptablePending => 'Ha llegado un mensaje, pero aún no se puede leer: restaurando la sesión segura…';

  @override
  String get liquidGlassTitle => 'Cristal líquido';

  @override
  String get liquidGlassSubtitle => 'Barras e islas con refracción. Desactívalo para el material sencillo: gasta menos batería y calienta menos.';

  @override
  String get billingPendingTitle => 'Esperando el pago';

  @override
  String get billingPendingBody => 'El pedido se creó pero el pago aún no está confirmado. Completa el pago con el método elegido: Premium se activará solo.';

  @override
  String get callsHideAddressTitle => 'Ocultar mi dirección en las llamadas';

  @override
  String get callsHideAddressSubtitle => 'A través de nuestro servidor: la otra persona no verá tu dirección IP, pero el retraso puede aumentar';

  @override
  String get desktopJoinRoomByLink => 'Unirse con un enlace';

  @override
  String get desktopJoinRoomLinkHint => 'Pega el enlace de invitación';

  @override
  String get desktopJoinRoomLinkInvalid => 'Este no es un enlace de invitación a una sala';

  @override
  String get desktopRoomLimitTitle => 'Límite de salas alcanzado';

  @override
  String desktopRoomLimitCreate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Puedes crear como máximo $count salas.',
      one: 'Puedes crear como máximo $count sala.',
    );
    return '$_temp0';
  }

  @override
  String desktopRoomLimitJoin(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Puedes estar como máximo en $count salas. Para unirte a una nueva, sal primero de una de tus salas.',
      one: 'Puedes estar como máximo en $count sala. Para unirte a una nueva, sal primero de una de tus salas.',
    );
    return '$_temp0';
  }

  @override
  String get desktopRoomLimitPremium => 'Con Premium este límite es mayor: la suscripción se gestiona en la app del teléfono.';

  @override
  String get desktopOfflineLockTitle => 'Pedir la contraseña tras mucho tiempo sin conexión';

  @override
  String get desktopOfflineLockDescription => 'Si este ordenador no contacta con el servidor durante más tiempo del indicado, pedirá la contraseña al iniciarse. Un ordenador perdido nunca recibe el cierre de sesión remoto, pero sí alcanza este límite.';

  @override
  String get desktopOfflineLockNever => 'Nunca';

  @override
  String get desktopOfflineLockDays7 => '7 días';

  @override
  String get desktopOfflineLockDays14 => '14 días';

  @override
  String get desktopOfflineLockDays30 => '30 días';

  @override
  String get desktopPollTitle => 'Encuesta';

  @override
  String get desktopPollAnonymous => 'Encuesta anónima';

  @override
  String get desktopPollClosed => 'Cerrada';

  @override
  String desktopPollVoters(Object count) {
    return 'Han votado: $count';
  }

  @override
  String get desktopPollMultipleHint => 'Puedes elegir varias';

  @override
  String get desktopPollCloseAction => 'Cerrar la encuesta';

  @override
  String get desktopEventTitle => 'Evento';

  @override
  String get desktopEventGoing => 'Voy';

  @override
  String get desktopEventMaybe => 'Quizá';

  @override
  String get desktopEventNo => 'No voy';

  @override
  String get desktopPollNewTitle => 'Nueva encuesta';

  @override
  String get desktopPollQuestionHint => 'Pregunta';

  @override
  String desktopPollOptionHint(Object index) {
    return 'Opción $index';
  }

  @override
  String get desktopPollAddOption => 'Añadir opción';

  @override
  String get desktopPollCreateAction => 'Crear';

  @override
  String get desktopPollNeedTwo => 'Hace falta una pregunta y al menos dos opciones';

  @override
  String get desktopPollMultipleLabel => 'Varias respuestas';

  @override
  String get desktopPollAnonymousLabel => 'Anónima';

  @override
  String get desktopEventNewTitle => 'Nuevo evento';

  @override
  String get desktopEventTitleHint => 'Título';

  @override
  String get desktopEventDescriptionHint => 'Descripción';

  @override
  String get desktopEventLocationHint => 'Lugar';

  @override
  String get desktopEventPickWhen => 'Elegir fecha y hora';

  @override
  String get desktopEventNeedTitleAndDate => 'Hacen falta un título y una fecha';

  @override
  String get desktopViewerOpenExternally => 'Abrir en otra app';

  @override
  String get desktopViewerSaveAs => 'Guardar como…';

  @override
  String desktopViewerPage(Object page, Object total) {
    return 'Página $page de $total';
  }

  @override
  String get desktopViewerFailed => 'No se ha podido mostrar el archivo';

  @override
  String get desktopViewerPageFailed => 'No se pudo mostrar esta página';

  @override
  String get desktopViewerTooLarge => 'El archivo es demasiado grande para mostrarlo aquí';

  @override
  String get desktopSupportAttach => 'Adjuntar un archivo';

  @override
  String desktopSupportAttachHint(Object limit) {
    return 'Una captura de pantalla o un archivo de registro: hasta $limit. El adjunto se cifra junto con el mensaje.';
  }

  @override
  String desktopSupportTooLarge(Object limit) {
    return 'El archivo supera $limit y no se puede enviar';
  }

  @override
  String get desktopSupportUnreadable => 'No se pudo leer el archivo';

  @override
  String get desktopSupportRemoveAttachment => 'Quitar el adjunto';

  @override
  String desktopSupportMegabytes(Object value) {
    return '$value MB';
  }

  @override
  String get desktopSupportYou => 'Tú';

  @override
  String get desktopSupportShrunk => 'La imagen se redujo para que quepa';

  @override
  String get desktopStickerPackTitle => 'Paquete de pegatinas';

  @override
  String get desktopStickerPackAddPlain => 'Añadir el paquete';

  @override
  String get desktopStickerPackInstalled => 'Instalado';

  @override
  String get desktopStickerPackInstalling => 'Instalando…';

  @override
  String get desktopStickerPackOwn => 'Este es tu propio paquete';

  @override
  String get desktopStickerPackNoAuthor => 'Se desconoce el autor del paquete: abre la misma pegatina en un chat individual';

  @override
  String desktopStickerPackInstallingProgress(Object done, Object total) {
    return 'Instalando… $done/$total';
  }

  @override
  String desktopStickerPackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pegatinas',
      one: '$count pegatina',
    );
    return '$_temp0';
  }

  @override
  String desktopStickerPackAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Añadir $count pegatinas',
      one: 'Añadir $count pegatina',
    );
    return '$_temp0';
  }

  @override
  String get desktopPairingTitle => 'Conecta Secretly Desktop';

  @override
  String desktopPairingHowTo(String settings, String devices, String button) {
    return 'En el teléfono abre Secretly → $settings → $devices → «$button» y escanea este código QR.';
  }

  @override
  String get desktopPairingPreparingQr => 'Preparando el QR…';

  @override
  String get desktopPairingQrUnavailable => 'QR no disponible';

  @override
  String get desktopPairingCodeExpired => 'El código ha caducado: actualizando…';

  @override
  String desktopPairingCodeValidFor(Object time) {
    return 'El código es válido $time más';
  }

  @override
  String get desktopPairingPrepareFailed => 'No se pudo preparar el código. Comprueba tu conexión a internet e inténtalo de nuevo.';

  @override
  String get desktopPairingRevoked => 'Este dispositivo se eliminó de la cuenta, por eso no se crea ningún código.\nVuelve a conectar el ordenador: recibirá una identidad de dispositivo nueva y la anterior seguirá revocada. Solo una confirmación desde el teléfono da acceso a las conversaciones.';

  @override
  String get desktopPairingPreparingNew => 'Preparando una conexión nueva…';

  @override
  String get desktopPairingConnectAsNew => 'Conectar como dispositivo nuevo';

  @override
  String get desktopPairingIdentityResetFailed => 'No se pudo recrear la identidad del dispositivo. Reinicia la aplicación e inténtalo de nuevo.';

  @override
  String get desktopPairingWaitingConfirm => 'Esperando la confirmación…';

  @override
  String get desktopPairingNewQr => 'Generar un QR nuevo';

  @override
  String get desktopPairingCreatingRequest => 'Creando la solicitud…';

  @override
  String get desktopPairingReadyToScan => 'Listo para escanear';

  @override
  String get desktopPairingWaitingScan => 'Esperando el escaneo en el teléfono…';

  @override
  String get desktopPairingScannedConfirmOnPhone => 'QR escaneado: confírmalo en el teléfono.';

  @override
  String get desktopPairingFetchingProfile => 'Obteniendo el perfil y las claves…';

  @override
  String get desktopPairingConnectedLoading => 'Conectado. Cargando…';

  @override
  String get desktopPairingConnectionError => 'Error de conexión. Inténtalo de nuevo.';

  @override
  String get desktopMenuReaction => 'Reacción';

  @override
  String get desktopMenuContinueInTopic => 'Continuar en un tema';

  @override
  String get desktopMenuCopySelection => 'Copiar la selección';

  @override
  String get desktopMenuCopyText => 'Copiar el texto';

  @override
  String get desktopMenuCopyLink => 'Copiar el enlace';

  @override
  String get desktopMenuTranslate => 'Traducir';

  @override
  String get desktopMenuHideTranslation => 'Ocultar la traducción';

  @override
  String get desktopMenuSelect => 'Seleccionar';

  @override
  String get desktopMenuPhotoOrVideo => 'Foto o vídeo';

  @override
  String get desktopMenuContact => 'Contacto';

  @override
  String get desktopMenuLocation => 'Ubicación';

  @override
  String get desktopListPinned => 'FIJADOS';

  @override
  String get desktopListToday => 'HOY';

  @override
  String get desktopListYesterday => 'AYER';

  @override
  String get desktopListThisWeek => 'ESTA SEMANA';

  @override
  String get desktopListEarlier => 'ANTES';

  @override
  String get desktopListNothingFound => 'No se ha encontrado nada';

  @override
  String get desktopListAddFavourite => 'Añadir a favoritos';

  @override
  String get desktopListRemoveFavourite => 'Quitar de favoritos';

  @override
  String get desktopListMute => 'Silenciar';

  @override
  String get desktopListMarkRead => 'Marcar como leído';

  @override
  String get desktopListArchive => 'Archivar';

  @override
  String get desktopListFolders => 'Carpetas';

  @override
  String get desktopListCreate => 'Crear';

  @override
  String get desktopListTyping => 'escribiendo';

  @override
  String get desktopListDraftPrefix => 'Borrador: ';

  @override
  String desktopListDiscussion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Conversación · $count participantes',
      one: 'Conversación · $count participante',
    );
    return '$_temp0';
  }

  @override
  String get desktopCallServerSilent => 'El servidor no respondió. Inténtalo de nuevo o sal de la llamada.';

  @override
  String get desktopCallRoomMissing => 'La sala no está disponible en el servidor: no se puede iniciar una llamada en ella.';

  @override
  String get desktopCallNoServer => 'Sin conexión con el servidor. Comprueba tu conexión.';

  @override
  String get desktopCallJoinFailed => 'No se pudo entrar en la llamada. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String desktopCallSharingScreen(Object name) {
    return '$name está compartiendo la pantalla';
  }

  @override
  String get desktopCallRoomEmpty => 'Aún no se ha escrito nada en la sala';

  @override
  String get desktopCallMessageHint => 'Mensaje a la sala…';

  @override
  String get desktopCallSendToRoom => 'Enviar a la sala';

  @override
  String desktopCallParticipantsTab(Object count) {
    return 'Participantes · $count';
  }

  @override
  String get desktopCallNotesTab => 'Notas';

  @override
  String get desktopCallLinkCopied => 'Enlace copiado';

  @override
  String get desktopCallFailed => 'No se pudo';

  @override
  String desktopCallFailedWith(Object error) {
    return 'No se pudo: $error';
  }

  @override
  String get desktopCallMicOn => 'Activar el micrófono';

  @override
  String get desktopCallMicOff => 'Desactivar el micrófono';

  @override
  String get desktopCallCamOn => 'Activar la cámara';

  @override
  String get desktopCallCamOff => 'Desactivar la cámara';

  @override
  String get desktopCallNoMediaVideo => 'El servidor no facilitó un canal de medios: el vídeo no está disponible';

  @override
  String get desktopCallLayoutSingle => 'Uno';

  @override
  String get desktopCallLayoutGrid => 'Cuadrícula';

  @override
  String get desktopCallShowOneLarge => 'Mostrar a una persona en grande';

  @override
  String get desktopCallShowGrid => 'Mostrar a todos en cuadrícula';

  @override
  String get desktopCallScreen => 'Pantalla';

  @override
  String get desktopCallShareStop => 'Dejar de compartir la pantalla';

  @override
  String get desktopCallShareStart => 'Compartir la pantalla';

  @override
  String get desktopCallNoMediaScreen => 'El servidor no facilitó un canal de medios: no se puede compartir la pantalla';

  @override
  String get desktopCallLeave => 'Salir';

  @override
  String get desktopCallLeaveCall => 'Salir de la llamada';

  @override
  String get desktopCallNoMediaBoth => 'El servidor no facilitó un canal de medios: esta llamada no tendrá ni sonido ni vídeo';

  @override
  String get desktopCallDiscussion => 'Conversación';

  @override
  String desktopCallDiscussionOf(Object title) {
    return 'Conversación · $title';
  }

  @override
  String get desktopCallEncrypted => 'La llamada está cifrada de extremo a extremo';

  @override
  String get desktopRoomCallTransportEncrypted => 'Cifrada en tránsito hasta nuestro servidor de medios; aún no de extremo a extremo';

  @override
  String desktopCallDurationOnAir(Object duration, Object count) {
    return '$duration · $count en directo';
  }

  @override
  String get desktopCallExitFullScreen => 'Salir de pantalla completa';

  @override
  String get desktopCallFullScreen => 'Pantalla completa';

  @override
  String get desktopCallDemoRoom => 'Sala de demostración';

  @override
  String get desktopCallNoCallYet => 'Todavía no hay llamada';

  @override
  String get desktopCallDemoExplain => 'Solo existe en este ordenador y no está en el servidor, así que no se puede iniciar una llamada. En una sala real el botón funciona.';

  @override
  String get desktopCallStartHint => 'Empieza: los demás verán la invitación en la sala';

  @override
  String get desktopCallVoiceOnly => 'Solo voz';

  @override
  String get desktopCallWithCamera => 'Con cámara';

  @override
  String get desktopCallConnecting => 'Conectando…';

  @override
  String get desktopCallOngoing => 'Hay una conversación en curso';

  @override
  String desktopCallOnAir(Object count) {
    return '$count en directo';
  }

  @override
  String get desktopCallJoin => 'Unirse';

  @override
  String get desktopCallFullScreenShort => 'Pantalla completa';

  @override
  String get desktopCallReconnecting => 'reconectando';

  @override
  String get desktopCallCannotHear => 'no oye';

  @override
  String get desktopCallSharingShort => 'comparte la pantalla';

  @override
  String get desktopCallCameraOn => 'cámara encendida';

  @override
  String get desktopCallPickDevice => 'Elegir un dispositivo';

  @override
  String get desktopCallPreparingLink => 'Preparando el enlace…';

  @override
  String get desktopCallInvite => 'Invitar';

  @override
  String desktopCallFps(Object fps) {
    return '$fps f/s';
  }

  @override
  String get desktopSettingsTitle => 'Ajustes';

  @override
  String get desktopSettingsGroupApp => 'Aplicación';

  @override
  String get desktopSettingsGroupPrivacy => 'Privacidad y seguridad';

  @override
  String get desktopSettingsGroupAccount => 'Cuenta y datos';

  @override
  String get desktopSettingsGeneralLabel => 'General';

  @override
  String get desktopSettingsGeneralSubtitle => 'Idioma, comportamiento de la app';

  @override
  String get desktopSettingsGeneralKeywords => 'idioma, configuración regional, enter, envío, entrada';

  @override
  String get desktopSettingsAppearanceLabel => 'Apariencia';

  @override
  String get desktopSettingsAppearanceSubtitle => 'Tema, acento, fondo del chat';

  @override
  String get desktopSettingsAppearanceKeywords => 'tema, acento, fondo, burbujas, color, oscuro, marcas, animación';

  @override
  String get desktopSettingsShortcutsLabel => 'Atajos de teclado';

  @override
  String get desktopSettingsShortcutsSubtitle => 'Qué pulsar para ir más rápido';

  @override
  String get desktopSettingsShortcutsKeywords => 'teclas, atajos, rápido, cmd, ctrl';

  @override
  String get desktopSettingsPowerLabel => 'Consumo de energía';

  @override
  String get desktopSettingsPowerSubtitle => 'Qué gasta la batería';

  @override
  String get desktopSettingsPowerKeywords => 'batería, animación, marcos, cristal, rendimiento, calor';

  @override
  String get desktopSettingsNotificationsLabel => 'Notificaciones';

  @override
  String get desktopSettingsNotificationsSubtitle => 'Sonidos, vista previa, silencio';

  @override
  String get desktopSettingsNotificationsKeywords => 'sonido, vista previa, silencio, no molestar, banner, texto';

  @override
  String get desktopSettingsCallsLabel => 'Llamadas';

  @override
  String get desktopSettingsCallsSubtitle => 'Recibir llamadas y compartir pantalla';

  @override
  String get desktopSettingsCallsKeywords => 'llamadas, entrantes, compartir pantalla, vídeo, audio';

  @override
  String get desktopSettingsMediaLabel => 'Sonido y vídeo';

  @override
  String get desktopSettingsMediaSubtitle => 'Cámara y micrófono para las llamadas';

  @override
  String get desktopSettingsMediaKeywords => 'cámara, micrófono, dispositivo, webcam, auriculares, sonido, vídeo';

  @override
  String get desktopSettingsPrivacyLabel => 'Privacidad';

  @override
  String get desktopSettingsPrivacySubtitle => 'Quién ve qué sobre ti';

  @override
  String get desktopSettingsPrivacyKeywords => 'quién ve, última vez, foto, llamadas, mensajes, reenvío, apodo, búsqueda, desconocidos';

  @override
  String get desktopSettingsSecurityLabel => 'Seguridad';

  @override
  String get desktopSettingsSecuritySubtitle => 'Cifrado y dispositivos verificados';

  @override
  String get desktopSettingsSecurityKeywords => 'cifrado, e2ee, verificados, bloqueo, contraseña, touch id, verificación';

  @override
  String get desktopSettingsBackupLabel => 'Copia de seguridad';

  @override
  String get desktopSettingsBackupSubtitle => 'Lo que salvará tu historial';

  @override
  String get desktopSettingsBackupKeywords => 'copia, respaldo, restaurar, safe backup, contraseña, medios';

  @override
  String get desktopSettingsBlockedLabel => 'Bloqueados';

  @override
  String get desktopSettingsBlockedSubtitle => 'A quién se le cierra el acceso';

  @override
  String get desktopSettingsBlockedKeywords => 'bloqueo, bloqueados, desbloquear, lista negra, spam';

  @override
  String get desktopSettingsDevicesLabel => 'Sesiones y dispositivos';

  @override
  String get desktopSettingsDevicesSubtitle => 'Sesiones activas';

  @override
  String get desktopSettingsDevicesKeywords => 'dispositivos, sesiones, qr, vinculación, cerrar sesión, copia';

  @override
  String get desktopSettingsAccountLabel => 'Cuenta';

  @override
  String get desktopSettingsAccountSubtitle => 'Perfil y cierre de sesión';

  @override
  String get desktopSettingsAccountKeywords => 'nombre, sobre mí, id, cerrar sesión, restablecer';

  @override
  String get desktopSettingsStorageLabel => 'Almacenamiento';

  @override
  String get desktopSettingsStorageSubtitle => 'Caché, descargas';

  @override
  String get desktopSettingsStorageKeywords => 'caché, espacio, borrar, medios, descargas';

  @override
  String get desktopSettingsSupportLabel => 'Soporte';

  @override
  String get desktopSettingsSupportSubtitle => 'Una conversación cifrada con nosotros';

  @override
  String get desktopSettingsSupportKeywords => 'soporte, ayuda, problema, error, escribir';

  @override
  String get desktopSettingsAboutLabel => 'Acerca de';

  @override
  String get desktopSettingsAboutKeywords => 'versión, compilación, licencias, sitio web';

  @override
  String get desktopSettingsDangerLabel => 'Eliminar la cuenta';

  @override
  String get desktopSettingsEndCallFirst => 'Termina primero la llamada activa.';

  @override
  String get desktopSettingsSignOutTitle => '¿Cerrar la sesión en este ordenador?';

  @override
  String get desktopSettingsSignOutBody => 'De este ordenador se eliminarán las conversaciones, las claves y la caché. La cuenta y el historial del teléfono no se tocan: el ordenador se puede vincular de nuevo con un código QR.';

  @override
  String get desktopSettingsSignOut => 'Cerrar sesión';

  @override
  String desktopSettingsSignOutFailed(Object error) {
    return 'No se pudo cerrar la sesión: $error';
  }

  @override
  String get desktopSettingsActive => 'activo';

  @override
  String get desktopGeneralSystemLanguage => 'Del sistema';

  @override
  String get desktopGeneralInterfaceLanguage => 'Idioma de la interfaz';

  @override
  String get desktopGeneralAppliesAtOnce => 'Se aplica de inmediato';

  @override
  String get desktopGeneralBehaviour => 'Comportamiento';

  @override
  String get desktopGeneralEnterSends => 'Enter envía el mensaje';

  @override
  String get desktopGeneralShiftEnterNewline => 'Shift+Enter inserta un salto de línea';

  @override
  String get desktopGeneralEnterNewline => 'Enter inserta un salto de línea, Shift+Enter envía';

  @override
  String get desktopGeneralHoverMenu => 'Menú al pasar el cursor sobre un mensaje';

  @override
  String get desktopGeneralHoverMenuOn => 'Encima del mensaje aparecen reacciones y acciones';

  @override
  String get desktopGeneralHoverMenuOff => 'Las acciones están en el botón derecho';

  @override
  String get desktopGeneralLinkPreviews => 'Vistas previas de enlaces';

  @override
  String get desktopGeneralLinkPreviewsOn => 'La tarjeta del enlace se envía junto con el mensaje';

  @override
  String get desktopGeneralLinkPreviewsOff => 'Los enlaces se envían sin tarjeta y no se abre ninguna página';

  @override
  String get desktopGeneralDoubleClickReply => 'Doble clic para responder';

  @override
  String get desktopGeneralDoubleClickReplyHint => 'Doble clic en un mensaje para responderlo. Sobre el texto, selecciona una palabra';

  @override
  String get desktopPowerAnimations => 'Animaciones';

  @override
  String get desktopPowerAnimationsHint => 'Todo está activado por defecto. Desactiva de arriba abajo si el portátil se calienta o se agota la batería.';

  @override
  String get desktopPowerFramesTitle => 'Animación de marcos y estados';

  @override
  String get desktopPowerFramesHint => 'Marcos de avatar animados y estados con emoji de los demás. La más costosa de las tres: desactívala primero.';

  @override
  String get desktopPowerGlassBubbles => 'Burbujas de cristal';

  @override
  String get desktopPowerGlassBubblesHint => 'Desenfoque detrás de los mensajes entrantes';

  @override
  String get desktopPowerMattePanels => 'Paneles mates';

  @override
  String get desktopPowerMattePanelsHint => 'Desenfoque en paneles y ventanas emergentes';

  @override
  String get desktopPowerNotAffectedTitle => 'Lo que esto no afecta';

  @override
  String get desktopPowerNotAffectedHint => 'La entrega de mensajes, el cifrado y las notificaciones funcionan igual con cualquier valor. Estos ajustes solo afectan al dibujado.';

  @override
  String get desktopNotifHidden => 'Oculto';

  @override
  String get desktopNotifSenderOnly => 'Solo el remitente';

  @override
  String get desktopNotifSenderAndText => 'Remitente y texto';

  @override
  String get desktopNotifUnavailableHere => 'No disponible en esta plataforma.';

  @override
  String get desktopNotifShowPreview => 'Mostrar una vista previa del mensaje';

  @override
  String get desktopNotifInSystem => 'En notificaciones y avisos emergentes';

  @override
  String get desktopNotifDirectChats => 'Chats individuales';

  @override
  String get desktopNotifDirectChatsHint => 'Avisos de los mensajes individuales';

  @override
  String get desktopNotifRooms => 'Salas';

  @override
  String get desktopNotifRoomsHint => 'Avisos de los mensajes en las salas';

  @override
  String get desktopNotifSound => 'Sonido';

  @override
  String get desktopNotifWhileFocused => 'Con la ventana abierta';

  @override
  String get desktopNotifWhileFocusedHint => 'Avisar también de mensajes de otros chats. Nunca del chat abierto';

  @override
  String get desktopNotifOwnWindows => 'Notificaciones como en Telegram';

  @override
  String get desktopNotifOwnWindowsHint => 'Ventanitas propias en la esquina de la pantalla: no quitan el foco y esperan mientras el ratón está encima. Desactivado: notificaciones del sistema de Windows.';

  @override
  String get desktopNotifDnd => 'No molestar';

  @override
  String get desktopNotifDndHint => 'Desactivar todas las notificaciones';

  @override
  String get desktopWallpaperNavy => 'Azul noche';

  @override
  String get desktopWallpaperGraphite => 'Grafito';

  @override
  String get desktopWallpaperTeal => 'Turquesa';

  @override
  String get desktopWallpaperPlum => 'Ciruela';

  @override
  String get desktopWallpaperWine => 'Vino';

  @override
  String get desktopWallpaperMint => 'Menta';

  @override
  String get desktopWallpaperLavender => 'Lavanda';

  @override
  String get desktopWallpaperSunset => 'Atardecer';

  @override
  String get desktopWallpaperPeach => 'Melocotón';

  @override
  String get desktopWallpaperSky => 'Cielo';

  @override
  String get desktopWallpaperMidnight => 'Medianoche';

  @override
  String get desktopAppearanceHint => 'El esquema de esta ventana. El teléfono tiene el suyo: este ajuste no viaja a ninguna parte.';

  @override
  String get desktopAppearanceScheme => 'Esquema';

  @override
  String get desktopAppearanceDark => 'Oscuro';

  @override
  String get desktopAppearanceLight => 'Claro';

  @override
  String get desktopAppearanceAccent => 'Acento de la interfaz';

  @override
  String get desktopAppearanceAccentHint => 'Botones, tus burbujas y las selecciones en toda la aplicación.';

  @override
  String get desktopAppearanceWallpaper => 'Fondo del chat';

  @override
  String get desktopAppearanceWallPulse => 'El fondo acompaña al mensaje';

  @override
  String get desktopAppearanceWallPulseHint => 'Una onda de luz recorre el patrón: hacia arriba al enviar, hacia abajo al recibir.';

  @override
  String get desktopAppearanceBubbleStyle => 'Estilo de las burbujas';

  @override
  String get desktopAppearanceBubbleStyleHint => 'El color de tus mensajes salientes en todos los chats.';

  @override
  String get desktopAppearanceSenderColour => 'Color del nombre del remitente';

  @override
  String get desktopAppearanceSenderColourHint => 'El color del apodo de la otra persona en los chats de grupo.';

  @override
  String get desktopAppearanceIndicatorColour => 'Color de los indicadores';

  @override
  String get desktopAppearanceTabTheme => 'Tema y texto';

  @override
  String get desktopAppearanceTabWallpaper => 'Fondo del chat';

  @override
  String get desktopAppearanceTabMessages => 'Mensajes';

  @override
  String get desktopAppearanceReset => 'Predeterminado';

  @override
  String get desktopAppearanceResetDone => 'La apariencia volvió a la predeterminada';

  @override
  String get desktopAppearanceResetUndo => 'Deshacer';

  @override
  String get desktopAppearanceAutosave => 'Se guarda automáticamente';

  @override
  String get desktopAppearancePremiumOnly => 'Esto es de Premium: la suscripción se gestiona en la app del teléfono';

  @override
  String get desktopAppearancePresets => 'Conjuntos listos';

  @override
  String get desktopAppearancePresetsHint => 'Acento, fondo, burbujas e indicadores con un clic';

  @override
  String get desktopAppearancePresetClassic => 'Clásico';

  @override
  String get desktopAppearancePresetOcean => 'Océano';

  @override
  String get desktopAppearancePresetSunset => 'Atardecer';

  @override
  String get desktopAppearancePresetForest => 'Bosque';

  @override
  String get desktopAppearancePresetNight => 'Noche';

  @override
  String get desktopAppearanceSystem => 'Sistema';

  @override
  String get desktopAppearanceDensity => 'Densidad de mensajes';

  @override
  String get desktopAppearanceDensityCozy => 'Cómoda';

  @override
  String get desktopAppearanceDensityCompact => 'Compacta';

  @override
  String get desktopAppearanceWallpaperAllChats => 'Fondo para todos los chats. Los animados brillan suavemente';

  @override
  String get desktopAppearanceStatic => 'Estáticos';

  @override
  String get desktopAppearanceLive => 'Animados';

  @override
  String get desktopAppearanceLiveBadge => 'LIVE';

  @override
  String get desktopAppearanceDim => 'Oscurecer';

  @override
  String get desktopAppearanceAnimPattern => 'Animación del patrón';

  @override
  String get desktopAppearanceLiveOnlyBadge => 'solo fondos animados';

  @override
  String get desktopWallAnimShortContinuous => 'Siempre';

  @override
  String get desktopWallAnimShortOnEnter => 'Al abrir';

  @override
  String get desktopWallAnimShortTap => 'Al hacer clic';

  @override
  String get desktopWallAnimShortOff => 'Desactivada';

  @override
  String desktopAppearanceGoLive(Object link) {
    return 'Elige $link para configurar la animación.';
  }

  @override
  String get desktopAppearanceGoLiveLink => 'fondos animados';

  @override
  String get desktopAppearanceShape => 'Forma';

  @override
  String get desktopAppearanceShapeSharp => 'Rectas';

  @override
  String get desktopAppearanceShapeMedium => 'Medias';

  @override
  String get desktopAppearanceShapeRound => 'Redondas';

  @override
  String get desktopAppearanceNamesMulti => 'Multicolor';

  @override
  String get desktopAppearanceIndicatorHint => 'Marcas de lectura en la lista de chats, enlaces y selección de texto';

  @override
  String get desktopAppearanceSummaryPrefix => 'Ahora:';

  @override
  String get desktopAppearanceSummaryDark => 'esquema oscuro';

  @override
  String get desktopAppearanceSummaryLight => 'esquema claro';

  @override
  String get desktopAppearanceSummarySystem => 'esquema del sistema';

  @override
  String desktopAppearanceSummaryBubbles(Object name) {
    return 'burbujas «$name»';
  }

  @override
  String desktopAppearanceSummaryText(Object size) {
    return 'texto $size';
  }

  @override
  String get desktopAppearancePreview => 'Vista previa';

  @override
  String get desktopAppearancePreviewReplay => 'Reabrir';

  @override
  String get desktopAppearancePreviewReplayHint => 'Reabrir el chat para ver la animación';

  @override
  String get desktopAppearancePreviewIncoming => 'Entrante';

  @override
  String get desktopAppearancePreviewIncomingHint => 'Recibir un mensaje';

  @override
  String get desktopAppearancePreviewChat => 'Equipo de diseño';

  @override
  String get desktopAppearancePreviewMembers => '5 miembros, 3 en línea';

  @override
  String desktopAppearancePreviewTyping(Object name) {
    return '$name está escribiendo…';
  }

  @override
  String get desktopAppearancePreviewAnna => 'Ana';

  @override
  String get desktopAppearancePreviewMax => 'Max';

  @override
  String get desktopAppearancePreviewLiza => 'Lisa';

  @override
  String get desktopAppearancePreviewMsg1 => 'He cambiado el fondo de nuestro chat, echadle un vistazo';

  @override
  String get desktopAppearancePreviewMsg2 => 'Los animados son geniales. Sobre todo la ola al escribir';

  @override
  String get desktopAppearancePreviewMsg3 => 'Ahora pruebo a poner los mismos';

  @override
  String get desktopAppearancePreviewMsg4 => '¿También se puede cambiar el tamaño del texto?';

  @override
  String get desktopAppearancePreviewMsg5 => 'Sí, en «Apariencia». Más en www.secretlyapp.com';

  @override
  String get desktopAppearancePreviewOwnDefault => 'Probando cómo quedan los nuevos ajustes';

  @override
  String get desktopAppearancePreviewReply1 => '¡Queda genial!';

  @override
  String get desktopAppearancePreviewReply2 => 'Oh, así está mucho mejor';

  @override
  String get desktopAppearancePreviewReply3 => 'Luego dime qué fondo elegiste';

  @override
  String get desktopAppearancePreviewReply4 => 'Ese color de burbujas te queda bien';

  @override
  String get desktopAppearancePreviewReply5 => 'Me pongo los mismos';

  @override
  String get desktopBackupEvery6h => 'Cada 6 horas';

  @override
  String get desktopBackupEvery12h => 'Cada 12 horas';

  @override
  String get desktopBackupDaily => 'Una vez al día';

  @override
  String get desktopBackupWeekly => 'Una vez por semana';

  @override
  String get desktopBackupOffWarning => 'La copia automática está desactivada: no habrá nada con lo que restaurar el historial';

  @override
  String get desktopBackupNeverRan => 'Activada, pero todavía no se ha ejecutado';

  @override
  String desktopBackupLastFailedWith(Object error) {
    return 'La última copia falló: $error';
  }

  @override
  String get desktopBackupLastFailed => 'La última copia falló';

  @override
  String get desktopBackupStale => 'La copia lleva tiempo sin actualizarse';

  @override
  String get desktopBackupFresh => 'La copia está al día';

  @override
  String get desktopBackupState => 'Estado';

  @override
  String get desktopBackupAutomatic => 'Copia automática';

  @override
  String get desktopBackupAutomaticHint => 'La copia está cifrada con tu contraseña. Sin ella no podemos restaurarla ni nosotros ni nadie más, así que hay que recordarla.';

  @override
  String get desktopBackupCreateAuto => 'Crear automáticamente';

  @override
  String get desktopBackupUploadServer => 'Subir al servidor';

  @override
  String get desktopBackupUploadServerHint => 'Disponible desde cualquier dispositivo';

  @override
  String get desktopBackupKeepLocal => 'Guardar en este ordenador';

  @override
  String get desktopBackupKeepLocalHint => 'No depende de la red';

  @override
  String get desktopBackupIncludeMedia => 'Incluir los medios';

  @override
  String get desktopBackupIncludeMediaHint => 'La copia será bastante más grande';

  @override
  String get desktopBackupFrequency => 'Frecuencia';

  @override
  String get desktopBackupNowhereTitle => 'La copia no se guarda en ninguna parte';

  @override
  String get desktopBackupNowhereHint => 'La copia automática está activada pero ambos destinos están desactivados, así que no se crea ninguna copia. Activa el servidor o este ordenador.';

  @override
  String get desktopBackupRecoveryKey => 'Kit de recuperación';

  @override
  String get desktopBackupCreateRecoveryKey => 'Crear un kit de recuperación';

  @override
  String get desktopBackupRecoveryKeyHint => 'Lo necesitarás si no queda ningún dispositivo con Secretly. Guárdalo aparte de la contraseña.';

  @override
  String desktopBackupKeyFailed(Object error) {
    return 'No se pudo crear la clave: $error';
  }

  @override
  String get desktopBackupKeyPassword => 'Contraseña del kit de recuperación';

  @override
  String get desktopBackupPasswordsDiffer => 'Las contraseñas no coinciden.';

  @override
  String get desktopBackupKeyPasswordHint => 'Esta contraseña cifra el propio kit. No sustituye a la contraseña de la aplicación y no se guarda en ningún sitio: no se puede recuperar.';

  @override
  String get desktopBackupPasswordAgain => 'Otra vez';

  @override
  String desktopUnblockTitle(Object name) {
    return '¿Desbloquear a $name?';
  }

  @override
  String get desktopUnblockBody => 'Esta persona podrá volver a escribirte y llamarte.';

  @override
  String get desktopUnblockAction => 'Desbloquear';

  @override
  String get desktopPrivacyLastSeen => 'Última vez';

  @override
  String get desktopPrivacyProfilePhoto => 'Fotos de perfil';

  @override
  String get desktopPrivacyForwarding => 'Reenvío de mensajes';

  @override
  String get desktopPrivacyCalls => 'Llamadas';

  @override
  String get desktopPrivacyVoice => 'Mensajes de voz';

  @override
  String get desktopPrivacyMessages => 'Mensajes';

  @override
  String get desktopPrivacyNobody => 'Nadie';

  @override
  String get desktopPrivacyEverybody => 'Todos';

  @override
  String get desktopPrivacyContacts => 'Contactos';

  @override
  String get desktopPrivacyEncryption => 'Cifrado';

  @override
  String get desktopPrivacyEncryptionHint => 'Los mensajes, los archivos y las llamadas individuales están cifrados de extremo a extremo; las claves solo están en tus dispositivos. El cifrado de extremo a extremo de las llamadas grupales se activa de forma gradual: un candado en la llamada indica que está activo; sin él, la llamada solo se cifra en tránsito.';

  @override
  String get desktopPrivacyE2eeActive => 'El cifrado de extremo a extremo está activo';

  @override
  String get desktopPrivacyWhoSees => 'Quién ve';

  @override
  String get desktopPrivacyWhoSeesHint => 'Los mismos ajustes de visibilidad que en tu teléfono. «Contactos» lo aplica la aplicación; el servidor solo garantiza «Nadie».';

  @override
  String get desktopPrivacyVisibility => 'Visibilidad';

  @override
  String get desktopPrivacyByNickname => 'Visibilidad por apodo';

  @override
  String get desktopPrivacyByNicknameHint => 'Permitir que te encuentren por tu apodo';

  @override
  String get desktopPrivacySuggest => 'Sugerir personas en la búsqueda';

  @override
  String get desktopPrivacyStrangers => 'Chats nuevos de desconocidos';

  @override
  String get desktopPrivacyStrangersHint => 'Al archivo y sin notificaciones';

  @override
  String get desktopPrivacyAutoDelete => 'Eliminar mi cuenta';

  @override
  String get desktopPrivacyAutoDeleteHint => 'Si no inicias sesión durante más tiempo del elegido, eliminamos de nuestros servidores la cuenta, las claves, la copia del servidor y las colas de mensajes. La cuenta atrás se reinicia con cada inicio de sesión.';

  @override
  String get desktopPrivacyIfAbsent => 'Si no inicio sesión';

  @override
  String get desktopPrivacyIn1Month => 'Al cabo de 1 mes';

  @override
  String get desktopPrivacyIn3Months => 'Al cabo de 3 meses';

  @override
  String get desktopPrivacyIn6Months => 'Al cabo de 6 meses';

  @override
  String get desktopPrivacyIn1Year => 'Al cabo de un año';

  @override
  String get desktopPrivacyIn2Years => 'Al cabo de 2 años';

  @override
  String get desktopLockImmediately => 'En cuanto se pierde el foco';

  @override
  String desktopLockSeconds(Object value) {
    return '$value s';
  }

  @override
  String desktopLockMinutes(Object value) {
    return '$value min';
  }

  @override
  String desktopLockHours(Object value) {
    return '$value h';
  }

  @override
  String get desktopLockNoIdentityService => 'El servicio de verificación de identidad no está disponible: el bloqueo no se ha activado.';

  @override
  String get desktopLockNotConfirmed => 'El bloqueo no se activó: la confirmación no se completó.';

  @override
  String get desktopLockTitle => 'Bloqueo de la aplicación';

  @override
  String get desktopLockTouchIdHint => 'Pedir Touch ID para volver a entrar tras perder el foco.';

  @override
  String get desktopLockPasswordHint => 'Pedir la contraseña del dispositivo para volver a entrar tras perder el foco.';

  @override
  String get desktopLockEnableTouchId => 'Activar Touch ID';

  @override
  String get desktopLockEnableLock => 'Activar el bloqueo';

  @override
  String get desktopLockDevicePassword => 'Contraseña del dispositivo';

  @override
  String get desktopLockAfter => 'Bloquear al cabo de';

  @override
  String get desktopLockNow => 'Bloquear ahora';

  @override
  String get desktopDevicesEndSessionTitle => '¿Cerrar la sesión?';

  @override
  String desktopDevicesEndSessionBody(Object id) {
    return 'El dispositivo $id se desconectará de tu perfil. Para recuperar el acceso hará falta escanear el QR de nuevo. ¿Continuar?';
  }

  @override
  String get desktopDevicesEnd => 'Cerrar';

  @override
  String desktopDevicesEndFailed(Object error) {
    return 'No se pudo cerrar la sesión: $error';
  }

  @override
  String get desktopDevicesEnded => 'La sesión del dispositivo se ha cerrado.';

  @override
  String get desktopDevicesActiveSessions => 'Sesiones activas';

  @override
  String get desktopDevicesDemoHint => 'Modo de demostración · los dispositivos reales aparecerán al conectar un perfil';

  @override
  String get desktopDevicesThisComputer => 'macOS · Este ordenador';

  @override
  String get desktopDevicesDemoMac => 'MacBook Pro · Activo ahora';

  @override
  String get desktopDevicesDemoIphone => 'iOS 18.2 · hace 2 horas (demo)';

  @override
  String get desktopDevicesDemoIpad => 'iPadOS 18 · ayer (demo)';

  @override
  String get desktopDevicesThisDevice => 'Este dispositivo';

  @override
  String get desktopDevicesRemoteDevice => 'Dispositivo remoto';

  @override
  String get desktopDevicesDisconnect => 'Desconectar';

  @override
  String get desktopDevicesTitle => 'Dispositivos';

  @override
  String desktopDevicesTitleCount(Object count) {
    return 'Dispositivos · $count';
  }

  @override
  String get desktopDevicesHint => 'Los dispositivos vinculados a este perfil en el servidor de claves.';

  @override
  String get desktopDevicesLoadFailed => 'No se pudo cargar';

  @override
  String get desktopDevicesRetry => 'Reintentar';

  @override
  String get desktopDevicesNone => 'No se han encontrado dispositivos';

  @override
  String get desktopDevicesNotLinked => 'El perfil aún no está vinculado al servidor.';

  @override
  String get desktopDevicesRefresh => 'Actualizar la lista';

  @override
  String get desktopAccentCustom => 'Color propio';

  @override
  String get desktopPairTitle => 'Vincular un dispositivo';

  @override
  String get desktopPairHint => 'Muestra el código QR en el dispositivo nuevo o escanéalo desde el teléfono';

  @override
  String get desktopPairRequestFailed => 'No se pudo crear la solicitud de vinculación';

  @override
  String get desktopPairCodeCopied => 'Se ha copiado el contenido del QR';

  @override
  String get desktopPairNewTitle => 'Vincular un dispositivo nuevo';

  @override
  String get desktopPairNewHint => 'En el dispositivo nuevo abre Secretly y elige «Conectar por QR». Luego escanea el código de abajo.';

  @override
  String get desktopPairClose => 'Cerrar';

  @override
  String get desktopPairCopyCode => 'Copiar el código';

  @override
  String get desktopPairRefreshQr => 'Actualizar el QR';

  @override
  String desktopSyncPulled(Object count) {
    return 'Eventos nuevos descargados: $count';
  }

  @override
  String get desktopSyncTooOften => 'Demasiadas solicitudes: inténtalo más tarde';

  @override
  String get desktopSyncNothingNew => 'Listo · no hay eventos nuevos';

  @override
  String get desktopSyncDemoUnavailable => 'No disponible en el modo de demostración';

  @override
  String desktopSyncBlobsPulled(Object blobs, Object convos) {
    return 'Adjuntos descargados: $blobs (chats: $convos)';
  }

  @override
  String desktopSyncNoBlobs(Object convos) {
    return 'Listo · no hay adjuntos nuevos (chats: $convos)';
  }

  @override
  String get desktopSyncTitle => 'Historial de otros dispositivos';

  @override
  String get desktopSyncHint => 'Pedir al móvil el historial reciente de chats. Se usa si el ordenador ha estado sin conexión más de 7 días o se acaba de vincular por QR.';

  @override
  String get desktopSyncRunning => 'Sincronizando…';

  @override
  String get desktopSyncAskHistory => 'Pedir el historial';

  @override
  String get desktopSyncAsk => 'Pedir';

  @override
  String get desktopSyncBlobsRunning => 'Descargando adjuntos…';

  @override
  String get desktopSyncBlobsAction => 'Descargar los adjuntos';

  @override
  String get desktopSyncBlobsHint => 'Descarga los medios de los chats recientes cuando faltan los archivos en local (tras volver a vincular o un tiempo largo sin conexión).';

  @override
  String get desktopSyncBlobsShort => 'Descargar';

  @override
  String desktopServerBackupOk(Object stamp, Object size, Object profile) {
    return 'Copia en el servidor ✓ · $stamp · $size KB · perfil $profile';
  }

  @override
  String get desktopServerBackupPassword => 'Contraseña de la copia';

  @override
  String get desktopServerBackupPasswordHint => 'Con esta contraseña se cifra la copia y se restaura en cualquier dispositivo. Recuérdala: sin ella la copia no sirve y no se puede recuperar.';

  @override
  String get desktopServerBackupRepeat => 'Repite la contraseña';

  @override
  String get desktopServerBackupCreate => 'Crear la copia';

  @override
  String get desktopServerBackupTitle => 'Copia de seguridad en el servidor';

  @override
  String get desktopServerBackupHint => 'Una copia cifrada de la cuenta en el servidor de Secretly. Se restaura en cualquier dispositivo con «Restaurar desde el servidor» usando tu Secretly ID y la contraseña.';

  @override
  String get desktopServerBackupLoading => 'Subiendo…';

  @override
  String get desktopServerBackupCreateOnServer => 'Crear una copia en el servidor';

  @override
  String get desktopServerBackupUpdate => 'Actualizar la copia';

  @override
  String desktopFailedWith(Object error) {
    return 'No se pudo: $error';
  }

  @override
  String get desktopStorageDeleteModelTitle => '¿Eliminar el modelo de reconocimiento?';

  @override
  String get desktopStorageDeleteModelBody => 'La transcripción de los mensajes de voz dejará de funcionar hasta que el modelo se descargue de nuevo.';

  @override
  String get desktopStorageModelDeleted => 'Se ha eliminado el modelo';

  @override
  String desktopStorageDeleteFailed(Object error) {
    return 'No se pudo eliminar: $error';
  }

  @override
  String desktopStorageKb(Object value) {
    return '$value KB';
  }

  @override
  String desktopStorageMb(Object value) {
    return '$value MB';
  }

  @override
  String desktopStorageGb(Object value) {
    return '$value GB';
  }

  @override
  String get desktopStorageUsage => 'Uso';

  @override
  String get desktopStorageUsageHint => 'Caché y medios en este dispositivo';

  @override
  String desktopStorageClearHint(Object size) {
    return 'Se liberarán $size. Los mensajes, los archivos que enviaste y los recientes no se eliminan: no habría de dónde recuperarlos.';
  }

  @override
  String get desktopStorageClear => 'Borrar la caché';

  @override
  String get desktopStorageCounting => 'Calculando…';

  @override
  String get desktopStorageSpeechModel => 'Modelo de reconocimiento de voz';

  @override
  String get desktopStorageSpeechModelHint => 'Se usa para transcribir los mensajes de voz en este ordenador, sin enviar el audio a ninguna parte. Un borrado normal de la caché NO lo elimina: es grande y se descarga aparte.';

  @override
  String get desktopStorageDeleteModel => 'Eliminar el modelo';

  @override
  String desktopStorageMedia(Object size) {
    return 'Medios · $size';
  }

  @override
  String desktopStorageVoice(Object size) {
    return 'Voz · $size';
  }

  @override
  String desktopStorageOther(Object size) {
    return 'Otros · $size';
  }

  @override
  String get desktopStorageFree => 'Libre';

  @override
  String desktopStorageTotal(Object size) {
    return 'Total · $size';
  }

  @override
  String desktopAboutVersion(Object version, Object build) {
    return 'Versión $version · compilación $build';
  }

  @override
  String get desktopAboutTagline => 'Un mensajero cifrado de extremo a extremo. Sin publicidad. Código fuente bajo AGPL-3.0.';

  @override
  String get desktopAboutLicences => 'Licencias';

  @override
  String get desktopAboutWebsite => 'Sitio web';

  @override
  String get desktopDangerTitle => '¿Eliminar la cuenta de forma irreversible?';

  @override
  String get desktopDangerBody => 'El perfil, las claves, los datos locales y el historial de mensajes se eliminarán en este y otros dispositivos. No hay vuelta atrás.';

  @override
  String get desktopDangerDeleting => 'Eliminando la cuenta…';

  @override
  String desktopDangerFailed(Object error) {
    return 'No se pudo eliminar la cuenta: $error';
  }

  @override
  String get desktopDangerSection => 'Eliminación de la cuenta';

  @override
  String get desktopDangerDemo => 'Modo de demostración · no se puede eliminar sin un perfil conectado.';

  @override
  String get desktopDangerEnterId => 'Escribe tu Secretly ID para confirmar';

  @override
  String desktopDangerEnterIdExact(Object id) {
    return 'Escribe $id para confirmar';
  }

  @override
  String get desktopDangerAction => 'Eliminar la cuenta';

  @override
  String get desktopDangerIrreversible => 'Esta acción es irreversible. Se eliminarán todos tus datos, el historial de mensajes y las claves. No hay vuelta atrás.';

  @override
  String get desktopSecurityE2ee => 'Cifrado de extremo a extremo';

  @override
  String get desktopSecurityE2eeHint => 'Los mensajes, los archivos y las llamadas individuales se cifran en tu dispositivo, y las claves nunca salen de tus dispositivos. El servidor no puede leer el contenido, pero sí ve datos de servicio, como quién escribe a quién y cuándo. El cifrado de extremo a extremo de las llamadas grupales se activa de forma gradual: un candado en la llamada indica que está activo; sin él, la llamada solo se cifra en tránsito.';

  @override
  String get desktopSecurityVerifiedDevices => 'Dispositivos verificados';

  @override
  String get desktopSecurityVerifiedHint => 'Mientras esté activado, los mensajes no se envían a los dispositivos no confirmados de la otra persona. Protege frente a suplantaciones, pero un mensaje puede no llegar hasta que confirme uno nuevo. Solo chats individuales: no se aplica a los grupos.';

  @override
  String get desktopSecurityOnlyVerified => 'Solo dispositivos verificados';

  @override
  String get desktopSecurityBlocked => 'Los dispositivos no verificados se bloquean';

  @override
  String get desktopSecurityAllDevices => 'Los mensajes van a todos los dispositivos de la otra persona';

  @override
  String get desktopSecurityAppEntry => 'Entrada a la aplicación';

  @override
  String get desktopSecurityAppEntryHint => 'Una contraseña al abrir Secretly y después de que la ventana haya estado oculta más de un minuto. Se aplica a este ordenador.';

  @override
  String get desktopSecurityPersonalScopeHint => 'Una contraseña aparte para la categoría «Personales». Sin ella, los chats personales quedan abiertos a cualquiera que acceda a un ordenador desbloqueado.';

  @override
  String get desktopCallsInApp => 'Llamadas en la aplicación';

  @override
  String get desktopCallsInAppHint => 'Desactívalo para deshabilitar las llamadas por completo';

  @override
  String get desktopCallsAccept => 'Aceptar llamadas entrantes';

  @override
  String get desktopCallsAcceptHint => 'Podrán llamarte';

  @override
  String get desktopCallsDisabledHint => 'No disponible mientras las llamadas estén desactivadas';

  @override
  String get desktopCallsScreenShare => 'Compartir pantalla';

  @override
  String get desktopCallsScreenShareHint => 'Recibir la pantalla de otra persona es un permiso aparte: puede aparecer algo que no esperabas ver.';

  @override
  String get desktopCallsAcceptScreenShare => 'Aceptar pantalla compartida';

  @override
  String get desktopAccountIdCopied => 'Se ha copiado el Secretly ID';

  @override
  String get desktopAccountIdHint => 'Este identificador es lo que compartes para que te encuentren. No contiene ni número de teléfono ni correo.';

  @override
  String get desktopAccountCopy => 'Copiar';

  @override
  String get desktopAccountProfile => 'Perfil';

  @override
  String get desktopAccountProfileHint => 'Nombre, foto, estado';

  @override
  String get desktopAccountOpenProfile => 'Abrir la página del perfil';

  @override
  String desktopScopePasswordFor(Object name) {
    return 'Contraseña para «$name»';
  }

  @override
  String get desktopScopeMin4 => 'Al menos 4 caracteres';

  @override
  String get desktopScopeOn => 'La protección está activada';

  @override
  String desktopScopeOnFailed(Object error) {
    return 'No se pudo activar: $error';
  }

  @override
  String get desktopScopeOff => 'La protección está desactivada';

  @override
  String desktopScopeOffFailed(Object error) {
    return 'No se pudo desactivar: $error';
  }

  @override
  String get desktopScopePasswordsDiffer => 'Las contraseñas no coinciden';

  @override
  String get desktopScopeTitle => 'Protección con contraseña';

  @override
  String get desktopScopeOnWithPassword => 'Activada: contraseña';

  @override
  String get desktopScopeEnabled => 'Activada';

  @override
  String get desktopScopeDisabled => 'Desactivada';

  @override
  String get desktopScopeChangePassword => 'Cambiar la contraseña';

  @override
  String get desktopScopeLockNow => 'Bloquear';

  @override
  String desktopBlockedUnblocked(Object name) {
    return 'Se ha desbloqueado a $name';
  }

  @override
  String desktopBlockedUnblockFailed(Object error) {
    return 'No se pudo desbloquear: $error';
  }

  @override
  String get desktopBlockedTitle => 'Bloqueados';

  @override
  String get desktopBlockedEmptyHint => 'La lista está vacía. Se bloquea desde el menú de un chat.';

  @override
  String get desktopBlockedHint => 'Estas personas no pueden escribirte ni llamarte.';

  @override
  String get desktopBlockedNone => 'No hay nadie bloqueado';

  @override
  String get desktopSupportSent => 'Se ha enviado el mensaje';

  @override
  String get desktopSupportSendFailed => 'No se pudo enviar. Comprueba tu conexión.';

  @override
  String get desktopSupportUnavailable => 'El soporte no está disponible';

  @override
  String get desktopSupportUnavailableHint => 'El servicio de soporte está desactivado ahora mismo. Inténtalo más tarde o escribe desde el teléfono.';

  @override
  String get desktopSupportThread => 'La conversación con soporte';

  @override
  String get desktopSupportThreadHint => 'Los mensajes se cifran en tu dispositivo. El servidor solo guarda texto cifrado: únicamente el soporte puede leer la conversación.';

  @override
  String get desktopSupportNoReplies => 'Todavía no hay respuestas. Describe el problema: la respuesta llegará aquí.';

  @override
  String get desktopSupportWrite => 'Escribir a soporte';

  @override
  String get desktopSupportWriteHint => 'Se adjuntan automáticamente la versión de la compilación y el identificador del dispositivo: sin ellos el problema es casi imposible de reproducir.';

  @override
  String get desktopSupportDescribe => 'Describe qué ha pasado';

  @override
  String get desktopSupportSending => 'Enviando…';

  @override
  String get desktopSupportSend => 'Enviar';

  @override
  String get desktopChatsEmptyHint => 'Empieza a conversar desde el teléfono: los chats se sincronizan solos con el ordenador';

  @override
  String get desktopChatsPickOne => 'Elige un chat a la izquierda';

  @override
  String desktopChatsSendFailed(Object error) {
    return 'No se pudo enviar: $error';
  }

  @override
  String desktopChatsSendingTo(Object title) {
    return 'Enviando a «$title»';
  }

  @override
  String get desktopChatsFilterAll => 'Todos';

  @override
  String get desktopChatsFilterUnread => 'No leídos';

  @override
  String get desktopChatsFilterGroups => 'Grupos';

  @override
  String get desktopChatsFilterArchive => 'Archivo';

  @override
  String get desktopChatsFilterPersonal => 'Personales';

  @override
  String get desktopChatsRenameFolder => 'Cambiar el nombre de la carpeta';

  @override
  String get desktopChatsDeleteFolder => 'Eliminar la carpeta';

  @override
  String desktopChatsRenameFailed(Object error) {
    return 'No se pudo renombrar: $error';
  }

  @override
  String desktopChatsDeleteFolderTitle(Object name) {
    return '¿Eliminar la carpeta «$name»?';
  }

  @override
  String get desktopChatsDeleteFolderBody => 'Los chats se quedan donde están: solo se elimina la carpeta.';

  @override
  String desktopChatsDeleteFailed(Object error) {
    return 'No se pudo eliminar: $error';
  }

  @override
  String desktopChatsAddedToFolder(Object name) {
    return 'Añadido a «$name»';
  }

  @override
  String desktopChatsRemovedFromFolder(Object name) {
    return 'Quitado de «$name»';
  }

  @override
  String desktopChatsFolderChangeFailed(Object error) {
    return 'No se pudo cambiar la carpeta: $error';
  }

  @override
  String desktopChatsFolderCreated(Object name) {
    return 'Se ha creado la carpeta «$name»';
  }

  @override
  String desktopChatsFolderCreateFailed(Object error) {
    return 'No se pudo crear la carpeta: $error';
  }

  @override
  String get desktopChatsNewFolder => 'Carpeta nueva';

  @override
  String get desktopChatsFolderName => 'Nombre de la carpeta';

  @override
  String desktopChatsRemoveFromFolder(Object name) {
    return 'Quitar de «$name»';
  }

  @override
  String desktopChatsAddToFolder(Object name) {
    return 'A la carpeta «$name»';
  }

  @override
  String get desktopChatsNewFolderWithChat => 'Carpeta nueva con este chat…';

  @override
  String get desktopChatsRemoveFromPersonal => 'Quitar de personales';

  @override
  String get desktopChatsAddToPersonal => 'A personales';

  @override
  String get desktopChatsArchiveEmpty => 'El archivo está vacío';

  @override
  String get desktopChatsNoPersonal => 'No hay chats personales';

  @override
  String get desktopChatsPersonalLocked => 'Los chats personales están protegidos con contraseña';

  @override
  String get desktopChatsAllRead => 'Todo leído';

  @override
  String get desktopChatsFolderEmpty => 'Esta carpeta está vacía por ahora';

  @override
  String get desktopChatsNewChat => 'Chat nuevo';

  @override
  String get desktopChatsNewRoom => 'Sala nueva';

  @override
  String get desktopChatsStartFailed => 'No se pudo iniciar el chat: el perfil no está disponible';

  @override
  String get desktopChatsPhoto => 'Foto';

  @override
  String get desktopChatsVideo => 'Vídeo';

  @override
  String get desktopChatsAudio => 'Audio';

  @override
  String get desktopChatsVoiceMessage => 'Mensaje de voz';

  @override
  String get desktopChatsVoiceShort => 'Voz';

  @override
  String get desktopChatsLink => 'Enlace';

  @override
  String get desktopChatsSticker => 'Pegatina';

  @override
  String desktopChatsStickerWith(Object label) {
    return 'Pegatina $label';
  }

  @override
  String desktopChatsPoll(Object question) {
    return '📊 Encuesta: $question';
  }

  @override
  String get desktopChatsUnknown => 'desconocido';

  @override
  String get desktopChatsMember => 'Miembro';

  @override
  String get desktopChatsSoundOn => 'Activar el sonido';

  @override
  String get desktopChatsSoundOff => 'Sin sonido';

  @override
  String get desktopMuteMenu => 'Silenciar…';

  @override
  String get desktopMuteFor1h => 'Durante 1 hora';

  @override
  String get desktopMuteFor8h => 'Durante 8 horas';

  @override
  String get desktopMuteFor2d => 'Durante 2 días';

  @override
  String get desktopMuteForever => 'Hasta que lo vuelva a activar';

  @override
  String get desktopMuteMentionsOnly => 'Solo menciones';

  @override
  String get desktopChatsClearHistoryTitle => '¿Borrar el historial?';

  @override
  String desktopChatsClearHistoryBody(Object title) {
    return 'Se eliminarán todos los mensajes del chat «$title» en este dispositivo.';
  }

  @override
  String get desktopChatsClear => 'Borrar';

  @override
  String get desktopChatsHistoryClearedBoth => 'El historial se ha borrado en ambos lados';

  @override
  String get desktopChatsHistoryCleared => 'Se ha borrado el historial';

  @override
  String get desktopChatsDeleteChatTitle => '¿Eliminar el chat?';

  @override
  String desktopChatsDeleteChatBody(Object title) {
    return 'El chat «$title» se eliminará por completo de este dispositivo.';
  }

  @override
  String get desktopRoomDeleteLeaveMenu => 'Eliminar y salir';

  @override
  String desktopRoomDeleteLeaveTitle(String title) {
    return '¿Eliminar y salir de «$title»?';
  }

  @override
  String get desktopRoomDeleteLeaveBody => 'Saldrás de la sala y dejarás de recibir sus mensajes, y el chat se eliminará de este ordenador. Solo podrás volver con una nueva invitación.';

  @override
  String get desktopRoomDeleteLeaveAction => 'Salir y eliminar';

  @override
  String get desktopChatsRooms => 'Salas';

  @override
  String get desktopChatsGeneralTopic => 'General';

  @override
  String get desktopChatsNewTopicEllipsis => 'Tema nuevo…';

  @override
  String desktopChatsBranch(Object title) {
    return 'Rama «$title»';
  }

  @override
  String get desktopChatsRename => 'Renombrar';

  @override
  String get desktopChatsIcon => 'Icono';

  @override
  String get desktopChatsDeleteBranch => 'Eliminar la rama';

  @override
  String get desktopChatsBranchIcon => 'Icono de la rama';

  @override
  String get desktopChatsBranchIconHint => 'El icono sustituye a la almohadilla delante del nombre. Los de color prometen lo que hay dentro: verde una llamada, rojo algo urgente. El resto son grises para no competir con el nombre.';

  @override
  String get desktopChatsHash => 'Almohadilla';

  @override
  String desktopChatsBranchFailed(Object error) {
    return 'No se pudieron cambiar las ramas: $error';
  }

  @override
  String get desktopChatsNewTopic => 'Tema nuevo';

  @override
  String get desktopChatsRenameTopic => 'Cambiar el nombre del tema';

  @override
  String get desktopChatsTopicName => 'Nombre del tema';

  @override
  String desktopChatsReactionFailed(Object error) {
    return 'No se pudo guardar la reacción: $error';
  }

  @override
  String desktopChatsReactionLocal(Object error) {
    return 'La reacción se aplicó en local pero no llegó a la otra persona: $error';
  }

  @override
  String get desktopChatsRevealFailed => 'No se pudo mostrar el archivo en Finder';

  @override
  String desktopChatsVideoOpenFailed(Object error) {
    return 'No se pudo abrir el vídeo: $error';
  }

  @override
  String get desktopChatsVideoUnavailable => 'El vídeo no está disponible';

  @override
  String desktopChatsFileFetchFailed(Object error) {
    return 'No se pudo obtener el archivo: $error';
  }

  @override
  String get desktopChatsSaveAttachment => 'Guardar el adjunto';

  @override
  String get desktopChatsFileUnavailable => 'El archivo no está disponible';

  @override
  String desktopChatsSaveFailed(Object error) {
    return 'No se pudo guardar: $error';
  }

  @override
  String desktopChatsOpenFailedWith(Object error) {
    return 'No se pudo abrir el archivo: $error';
  }

  @override
  String get desktopChatsOpenFailed => 'No se pudo abrir el archivo';

  @override
  String desktopChatsOpenFailedShort(Object error) {
    return 'No se pudo abrir: $error';
  }

  @override
  String get desktopFileRiskTitle => '¿Abrir este archivo?';

  @override
  String desktopFileRiskExtension(Object ext) {
    return 'Este archivo tiene la extensión $ext y puede ejecutar un programa que dañe tu ordenador. Ábrelo solo si confías en quien lo envió.';
  }

  @override
  String get desktopFileRiskNoExtension => 'Este archivo no tiene extensión, así que tu ordenador podría ejecutarlo como un programa. Ábrelo solo si confías en quien lo envió.';

  @override
  String desktopFileRiskMismatch(Object ext) {
    return 'Quien lo envió lo presentó como imagen, audio, vídeo o PDF, pero su extensión real es $ext. Así se disfrazan los archivos peligrosos: ábrelo solo si confías en quien lo envió.';
  }

  @override
  String get desktopFileRiskShowInFolder => 'Mostrar en la carpeta';

  @override
  String get desktopFileRiskOpenAnyway => 'Abrir de todos modos';

  @override
  String desktopChatsPlayFailed(Object error) {
    return 'No se pudo reproducir: $error';
  }

  @override
  String get desktopChatsNoCallPeer => 'No se pudo determinar a quién llamar.';

  @override
  String get desktopChatsCallsNotReady => 'El servicio de llamadas no está listo.';

  @override
  String get desktopChatsCallInProgress => 'Ya hay una llamada en curso.';

  @override
  String get desktopChatsEditFailed => 'No se pudo editar el mensaje.';

  @override
  String get desktopChatsNoRecipient => 'No se pudo determinar el destinatario.';

  @override
  String get desktopChatsDeleteMessageTitle => '¿Eliminar el mensaje?';

  @override
  String get desktopChatsDeleteMessagesTitle => '¿Eliminar los mensajes seleccionados?';

  @override
  String get desktopChatsDeleteOthersHint => 'Los mensajes de otras personas se eliminarán solo para ti.';

  @override
  String get desktopChatsDeleteForAll => 'Eliminar para todos';

  @override
  String get desktopChatsDeleteForMeOnly => 'Eliminar solo para mí';

  @override
  String get desktopChatsDeleteForMe => 'Eliminar para mí';

  @override
  String get desktopChatsSavePrivacyBlocked => 'Este mensaje no se puede guardar por restricciones de privacidad.';

  @override
  String get desktopChatsNothingToSave => 'El adjunto no se ha descargado: no hay nada que guardar';

  @override
  String get desktopChatsSavedPartly => 'Guardado en Favoritos, pero no todo';

  @override
  String get desktopChatsSaved => 'Guardado en Favoritos';

  @override
  String get desktopChatsForwardPrivacyBlocked => 'Este mensaje no se puede reenviar por restricciones de privacidad.';

  @override
  String desktopChatsForwardFailed(Object error) {
    return 'No se pudo reenviar: $error';
  }

  @override
  String get desktopChatsNothingToForward => 'El adjunto no se ha descargado: no hay nada que reenviar';

  @override
  String desktopChatsForwardedPartly(Object title) {
    return 'Reenviado a «$title», pero no todo';
  }

  @override
  String desktopChatsForwarded(Object title) {
    return 'Reenviado a «$title»';
  }

  @override
  String desktopChatsFileNotSentElsewhere(Object text) {
    return 'El archivo no se ha enviado a la otra conversación: $text';
  }

  @override
  String get desktopChatsFileSendFailed => 'No se pudo enviar el archivo.';

  @override
  String desktopChatsPremiumFiles(Object text) {
    return '$text Con Premium puedes enviar archivos de hasta 1 GB.';
  }

  @override
  String get desktopChatsTypingEllipsis => 'escribiendo…';

  @override
  String get desktopChatsOnline => 'en línea';

  @override
  String desktopChatsSomeoneTyping(Object name) {
    return '$name está escribiendo';
  }

  @override
  String get desktopChatsLoadingList => 'Cargando la lista desde el almacenamiento local.';

  @override
  String get desktopChatsWillAppear => 'Los mensajes y las llamadas aparecerán aquí en cuanto abras un chat.';

  @override
  String get desktopRoomNoOpenHere => 'Desde aquí no se puede abrir una conversación';

  @override
  String get desktopRoomIdCopied => 'Se ha copiado el ID';

  @override
  String get desktopRoomAwaiting => 'Esperando aprobación';

  @override
  String get desktopRoomBlocked => 'Bloqueado';

  @override
  String get desktopRoomCopied => 'Copiado';

  @override
  String get desktopRoomChangeRole => 'Cambiar el rol';

  @override
  String get desktopRoomTransfer => 'Transferir la propiedad';

  @override
  String get desktopRoomBlockMember => 'Bloquear';

  @override
  String get desktopRoomKick => 'Expulsar';

  @override
  String get desktopRoomKickTitle => '¿Expulsar al miembro?';

  @override
  String desktopRoomKickBody(Object name) {
    return '$name perderá el acceso a la sala. Una invitación nueva lo devuelve.';
  }

  @override
  String get desktopRoomBlockTitle => '¿Bloquear al miembro?';

  @override
  String desktopRoomBlockBody(Object name) {
    return '$name no podrá volver a la sala ni con invitación hasta que se quite el bloqueo.';
  }

  @override
  String get desktopRoomTransferTitle => '¿Transferir la propiedad de la sala?';

  @override
  String desktopRoomTransferBody(Object name) {
    return '$name pasa a ser propietario y tú administrador. Solo el nuevo propietario puede deshacerlo.';
  }

  @override
  String get desktopRoomTransferAction => 'Transferir';

  @override
  String get desktopRoomClearTitle => '¿Borrar el historial?';

  @override
  String get desktopRoomClearBody => 'Se eliminarán todos los mensajes de la sala en este dispositivo.';

  @override
  String get desktopRoomLeaveTitle => '¿Salir de la sala?';

  @override
  String get desktopRoomLeaveBody => 'Dejarás de recibir mensajes. Para volver hará falta una invitación nueva.';

  @override
  String get desktopRoomLeave => 'Salir';

  @override
  String get desktopRoomInvite => 'Invitar';

  @override
  String get desktopRoomCopyId => 'Copiar el ID de la sala';

  @override
  String get desktopRoomMuteOff => 'Desactivar las notificaciones';

  @override
  String get desktopRoomUnarchive => 'Sacar del archivo';

  @override
  String get desktopRoomLeaveRoom => 'Salir de la sala';

  @override
  String get desktopRoomUntitled => 'Sin nombre';

  @override
  String get desktopRoomCopyInvite => 'Copiar la invitación';

  @override
  String get desktopRoomInviteCardTitle => 'Invitación a sala';

  @override
  String get desktopRoomInviteCardHint => 'Abre la tarjeta para ver la sala y unirte.';

  @override
  String get desktopRoomInviteAlreadyMember => 'Ya estás en la sala';

  @override
  String get desktopRoomInviteApprovalRequired => 'Se requiere aprobación';

  @override
  String get desktopRoomInviteDirectJoin => 'Unirse directamente';

  @override
  String get desktopRoomInviteWithHistory => 'con historial';

  @override
  String get desktopRoomInviteWithoutHistory => 'sin historial';

  @override
  String desktopRoomInviteInvitedBy(String name) {
    return 'Invita: $name';
  }

  @override
  String get desktopRoomInviteHistoryOn => 'El historial para nuevos miembros está activado';

  @override
  String get desktopRoomInviteHistoryOff => 'El historial para nuevos miembros está desactivado';

  @override
  String get desktopRoomInviteJoin => 'Unirse';

  @override
  String get desktopRoomInviteRequestAccess => 'Solicitar acceso';

  @override
  String get desktopRoomInviteOpenRequest => 'Abrir solicitud';

  @override
  String get desktopRoomInviteOpenRoom => 'Abrir sala';

  @override
  String desktopRoomInviteReplyQuote(String title) {
    return 'Invitación a «$title»';
  }

  @override
  String get desktopRoomSound => 'Sonido';

  @override
  String get desktopRoomTabInfo => 'Info';

  @override
  String get desktopRoomTabMembers => 'Miembros';

  @override
  String get desktopRoomTabMedia => 'Medios';

  @override
  String get desktopRoomTopics => 'TEMAS';

  @override
  String desktopRoomTopicsCount(Object count) {
    return 'TEMAS · $count';
  }

  @override
  String get desktopRoomDescription => 'Descripción';

  @override
  String get desktopRoomNotes => 'NOTAS';

  @override
  String get desktopRoomInformation => 'Información';

  @override
  String get desktopRoomId => 'ID de la sala';

  @override
  String get desktopRoomInviteLink => 'Enlace de invitación · haz clic para copiar';

  @override
  String get desktopRoomFavouriteHint => 'Una ficha en la barra y un lugar arriba en la lista';

  @override
  String get desktopRoomArchiveHint => 'Ocultar la sala de la lista principal';

  @override
  String get desktopRoomNoMembers => 'Sin miembros';

  @override
  String desktopRoomMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count miembros',
      one: '$count miembro',
    );
    return '$_temp0';
  }

  @override
  String get desktopRoomNobodyFound => 'No se ha encontrado a nadie';

  @override
  String get desktopRoomMembersUnavailable => 'La lista de miembros no está disponible.';

  @override
  String get desktopRoomInCall => 'EN LA LLAMADA';

  @override
  String get desktopRoomOnline => 'EN LÍNEA';

  @override
  String get desktopRoomOffline => 'SIN CONEXIÓN';

  @override
  String get desktopRoomShowAllMembers => 'Mostrar todos';

  @override
  String desktopRoomMoreHidden(Object count) {
    return '$count más: usa la búsqueda de arriba';
  }

  @override
  String get desktopRoomSearchMember => 'Buscar un miembro';

  @override
  String get desktopRoomJoinRequests => 'Solicitudes de acceso';

  @override
  String get desktopRoomAccept => 'Aceptar';

  @override
  String get desktopRoomDecline => 'Rechazar';

  @override
  String get desktopRoomRoleOwner => 'Propietario';

  @override
  String get desktopRoomRoleAdmin => 'Administrador';

  @override
  String get desktopRoomRoleModerator => 'Moderador';

  @override
  String get desktopRoomRoleRestricted => 'Restringido';

  @override
  String get desktopRoomRoleGuest => 'Invitado';

  @override
  String get desktopContactBlockTitle => '¿Bloquear?';

  @override
  String get desktopContactUnblockTitle => '¿Desbloquear?';

  @override
  String get desktopContactBlockBody => 'Esta persona ya no podrá enviarte mensajes ni llamarte.';

  @override
  String get desktopContactUnblockBody => 'Esta persona podrá volver a contactarte.';

  @override
  String get desktopContactBlock => 'Bloquear';

  @override
  String get desktopContactCallsNotReady => 'El servicio de llamadas todavía no está listo';

  @override
  String get desktopContactCallInProgress => 'Ya hay una llamada en curso';

  @override
  String desktopContactCallFailed(Object error) {
    return 'No se pudo iniciar la llamada: $error';
  }

  @override
  String get desktopContactAutoDelete => 'Eliminación automática de mensajes';

  @override
  String get desktopContactAutoDeleteUpdated => 'Se ha actualizado la eliminación automática';

  @override
  String get desktopContactClearBody => 'Se eliminarán todos los mensajes de este chat en este dispositivo.';

  @override
  String get desktopContactDeleteBody => 'El chat se eliminará por completo de este dispositivo.';

  @override
  String get desktopContactOff => 'Desactivado';

  @override
  String get desktopContactDisable => 'Desactivar';

  @override
  String get desktopContactDay1 => '1 día';

  @override
  String get desktopContactDays7 => '7 días';

  @override
  String get desktopContactDays30 => '30 días';

  @override
  String get desktopContactHour1 => '1 hora';

  @override
  String desktopContactMinutes(Object value) {
    return '$value min';
  }

  @override
  String get desktopContactOffline => 'sin conexión';

  @override
  String desktopContactSeenAt(Object time) {
    return 'visto a las $time';
  }

  @override
  String get desktopContactSeenYesterday => 'visto ayer';

  @override
  String desktopContactSeenOn(Object date) {
    return 'visto el $date';
  }

  @override
  String get desktopContactCopyId => 'Copiar el ID';

  @override
  String get desktopContactCopyIdShort => 'Copiar ID';

  @override
  String get desktopContactDisappearing => 'Eliminación automática en mis dispositivos';

  @override
  String get desktopContactDeleteChat => 'Eliminar el chat';

  @override
  String get desktopContactCall => 'Llamada';

  @override
  String get desktopContactBlockShort => 'Bloq.';

  @override
  String get desktopContactSecurity => 'Seguridad';

  @override
  String get desktopContactVerify => 'Verificar el contacto';

  @override
  String get desktopContactArchiveHint => 'Ocultar el chat de la lista principal';

  @override
  String get desktopThreadMessageHint => 'Mensaje…';

  @override
  String get desktopThreadPasteFailed => 'No se pudo pegar la imagen';

  @override
  String get desktopThreadNoScheduleEdit => 'Una edición no se puede programar: cambia algo ya enviado';

  @override
  String desktopThreadWillLeave(Object when) {
    return 'Saldrá $when';
  }

  @override
  String desktopThreadSeconds(Object value) {
    return '$value s';
  }

  @override
  String desktopThreadMinutes(Object value) {
    return '$value min';
  }

  @override
  String desktopThreadHours(Object value) {
    return '$value h';
  }

  @override
  String desktopThreadDays(Object value) {
    return '$value d';
  }

  @override
  String desktopThreadWeeks(Object value) {
    return '$value sem';
  }

  @override
  String desktopThreadSelected(Object count) {
    return 'Seleccionados: $count';
  }

  @override
  String get desktopThreadDisappearingOn => 'La eliminación automática está activada, solo en mis dispositivos';

  @override
  String get desktopThreadCallAction => 'Llamar';

  @override
  String get desktopThreadCallRoom => 'Llamada grupal';

  @override
  String get desktopThreadVideoCall => 'Videollamada';

  @override
  String get desktopThreadSearchShortcut => 'Buscar en el chat  Cmd F';

  @override
  String get desktopThreadHideDetails => 'Ocultar los detalles';

  @override
  String get desktopThreadShowDetails => 'Mostrar los detalles';

  @override
  String get desktopThreadMore => 'Más';

  @override
  String get desktopThreadPinned => 'Mensaje fijado';

  @override
  String get desktopThreadNoMatches => 'sin coincidencias';

  @override
  String get desktopThreadSearchHint => 'Buscar en el chat…';

  @override
  String get desktopThreadPrevMatch => 'Anterior (Mayús F3)';

  @override
  String get desktopThreadNextMatch => 'Siguiente (F3)';

  @override
  String get desktopThreadCloseEsc => 'Cerrar (Esc)';

  @override
  String get desktopThreadNewMessages => 'Mensajes nuevos';

  @override
  String desktopThreadUnreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sin leer',
      one: '$count sin leer',
    );
    return '$_temp0';
  }

  @override
  String get desktopThreadToday => 'Hoy';

  @override
  String get desktopThreadYesterday => 'Ayer';

  @override
  String get desktopProfileEmojiStatus => 'Estado con emoji';

  @override
  String get desktopProfileClearStatus => 'Quitar el estado';

  @override
  String get desktopProfileEmojiStatusPremiumOnly => 'El estado con emoji es parte de Premium; la suscripción se contrata en la app del teléfono';

  @override
  String get desktopProfileCosmeticPremiumOnly => 'Este marco o portada es parte de Premium; la suscripción se contrata en la app del teléfono';

  @override
  String desktopProfileApplyFailed(Object error) {
    return 'No se pudo aplicar: $error';
  }

  @override
  String get desktopProfileAvatarFrame => 'Marco del avatar';

  @override
  String get desktopProfileCover => 'Portada del perfil';

  @override
  String get desktopProfileNoFrame => 'Sin marco';

  @override
  String get desktopProfileNoCover => 'Sin portada';

  @override
  String get desktopProfileReadFailed => 'No se pudo leer el archivo';

  @override
  String get desktopProfilePhotoUpdated => 'Se ha actualizado la foto de perfil';

  @override
  String desktopProfilePhotoFailed(Object error) {
    return 'No se pudo actualizar la foto: $error';
  }

  @override
  String desktopProfilePhotoRemoveFailed(Object error) {
    return 'No se pudo quitar la foto: $error';
  }

  @override
  String get desktopProfileMine => 'Mi perfil';

  @override
  String get desktopProfileEdit => 'Editar';

  @override
  String get desktopProfileName => 'Nombre';

  @override
  String get desktopProfileChangePhoto => 'Cambiar la foto';

  @override
  String get desktopProfileFrameShort => 'Marco';

  @override
  String get desktopProfileCoverShort => 'Portada';

  @override
  String get desktopProfileStatus => 'Estado';

  @override
  String get desktopProfileAppearanceHint => 'Tema, acento y fondo del chat';

  @override
  String get desktopProfileAbout => 'Sobre mí';

  @override
  String get desktopProfileEmpty => 'Sin rellenar';

  @override
  String get desktopProfilePhoto => 'Foto de perfil';

  @override
  String get desktopProfileReplacePhoto => 'Sustituir la foto';

  @override
  String get desktopProfilePickPhoto => 'Elegir una foto';

  @override
  String get desktopProfilePickedHere => 'Elegida en este ordenador';

  @override
  String get desktopProfileSyncedWithPhone => 'Sincronizada con el teléfono';

  @override
  String get desktopProfileNotPicked => 'Sin elegir';

  @override
  String get desktopProfileRemovePhoto => 'Quitar la foto';

  @override
  String get desktopProfileInitialsStay => 'Quedarán las iniciales';

  @override
  String get desktopAvatarOpen => 'Abrir foto';

  @override
  String get desktopAvatarCropTitle => 'Recortar foto';

  @override
  String get desktopAvatarCropHint => 'Arrastra la foto; la rueda del ratón hace zoom';

  @override
  String get desktopAvatarRemoveConfirmTitle => '¿Eliminar la foto?';

  @override
  String get desktopAvatarRemoveConfirmBody => 'En lugar de la foto se verán las iniciales.';

  @override
  String get desktopAvatarRemoveOnPhone => 'Se elimina en el teléfono';

  @override
  String get desktopRoomPhotoUpdated => 'Foto del grupo actualizada';

  @override
  String get desktopRoomPhotoRemoved => 'Foto del grupo eliminada';

  @override
  String desktopRoomPhotoFailed(String error) {
    return 'No se pudo cambiar la foto del grupo: $error';
  }

  @override
  String get desktopProfileAccount => 'Cuenta';

  @override
  String get desktopProfileRecovery => 'Recuperación';

  @override
  String get desktopProfileRecoveryHint => 'Este ordenador está vinculado al teléfono y no guarda su propia frase de recuperación: la copia y el kit de recuperación devuelven la cuenta.';

  @override
  String get desktopProfileDevicesHint => 'Ordenadores y teléfonos conectados';

  @override
  String get desktopProfileFrameCaps => 'MARCO DEL AVATAR';

  @override
  String get desktopGalleryMedia => 'Medios';

  @override
  String get desktopGalleryFiles => 'Archivos';

  @override
  String get desktopGalleryLinks => 'Enlaces';

  @override
  String get desktopGalleryNoMedia => 'Sin medios';

  @override
  String get desktopGalleryNoFiles => 'Sin archivos';

  @override
  String get desktopGalleryNoAudio => 'Sin audio';

  @override
  String get desktopGalleryLoadFailed => 'No se pudieron cargar los adjuntos';

  @override
  String get desktopGalleryRetry => 'Reintentar';

  @override
  String get desktopSendMediaDroppedOnSwitch => 'Los archivos no se enviaron: la ventana de envío se cerró al cambiar de chat.';

  @override
  String get desktopGalleryNoLinks => 'Sin enlaces';

  @override
  String get desktopGalleryPathCopied => 'Se ha copiado la ruta';

  @override
  String get desktopGalleryOpen => 'Abrir';

  @override
  String get desktopGalleryView => 'Ver';

  @override
  String get desktopGalleryOpenInSystem => 'Abrir en el sistema';

  @override
  String get desktopGalleryRevealFinder => 'Mostrar en Finder';

  @override
  String get desktopGalleryRevealExplorer => 'Mostrar en el Explorador';

  @override
  String get desktopGalleryOpenFolder => 'Abrir la carpeta';

  @override
  String get desktopGalleryCopyPath => 'Copiar la ruta';

  @override
  String desktopGalleryBytes(Object value) {
    return '$value B';
  }

  @override
  String get desktopGalleryZeroBytes => '0 B';

  @override
  String desktopOutgoingFolderSingle(Object name) {
    return 'la carpeta «$name» no se puede enviar';
  }

  @override
  String get desktopOutgoingFoldersMany => 'las carpetas no se pueden enviar';

  @override
  String desktopOutgoingTooLargeOne(Object name, Object limit) {
    return '«$name» supera $limit MB';
  }

  @override
  String desktopOutgoingTooLargeMany(int count, Object limit) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos superan $limit MB',
      one: '$count archivo supera $limit MB',
    );
    return '$_temp0';
  }

  @override
  String desktopOutgoingEmptyOne(Object name) {
    return '«$name» está vacío';
  }

  @override
  String desktopOutgoingEmptyMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos están vacíos',
      one: '$count archivo está vacío',
    );
    return '$_temp0';
  }

  @override
  String desktopOutgoingUnreadableOne(Object name) {
    return 'no se pudo leer «$name»';
  }

  @override
  String desktopOutgoingUnreadableMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'no se pudieron leer $count archivos',
      one: 'no se pudo leer $count archivo',
    );
    return '$_temp0';
  }

  @override
  String get desktopOutgoingSending => 'Envío';

  @override
  String desktopOutgoingPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos',
      one: '$count fotos',
    );
    return '$_temp0';
  }

  @override
  String desktopOutgoingVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vídeos',
      one: '$count vídeos',
    );
    return '$_temp0';
  }

  @override
  String desktopOutgoingMedia(Object count) {
    return '$count medios';
  }

  @override
  String desktopOutgoingAudios(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count audios',
      one: '$count audios',
    );
    return '$_temp0';
  }

  @override
  String desktopOutgoingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos',
      one: '$count archivos',
    );
    return '$_temp0';
  }

  @override
  String get desktopCallsPickOne => 'Elige una llamada a la izquierda';

  @override
  String get desktopCallsPickHint => 'Aquí aparecerán los detalles y un botón para devolver la llamada';

  @override
  String get desktopCallsNone => 'Todavía no hay llamadas';

  @override
  String get desktopCallsNoneHint => 'El historial aparecerá tras la primera llamada';

  @override
  String get desktopCallsOutgoing => 'Saliente';

  @override
  String get desktopCallsIncoming => 'Entrante';

  @override
  String get desktopCallsGroup => 'grupal';

  @override
  String get desktopCallsVideoKind => 'vídeo';

  @override
  String get desktopCallsAudioKind => 'audio';

  @override
  String get desktopCallsMissed => 'perdida';

  @override
  String desktopPhotoCopyFailed(Object error) {
    return 'No se pudo copiar: $error';
  }

  @override
  String get desktopPhotoSave => 'Guardar la foto';

  @override
  String get desktopPhotoSaved => 'Guardado';

  @override
  String desktopPhotoRevealFailed(Object error) {
    return 'No se pudo mostrar en Finder: $error';
  }

  @override
  String get desktopPhotoLoadFailed => 'No se pudo cargar';

  @override
  String get desktopPhotoZoomOut => 'Alejar';

  @override
  String get desktopPhotoZoomReset => 'Restablecer el zoom';

  @override
  String get desktopPhotoZoomIn => 'Acercar';

  @override
  String get desktopPhotoCopy => 'Copiar';

  @override
  String desktopBubbleForwardedFrom(Object from) {
    return 'Reenviado de $from';
  }

  @override
  String get desktopBubbleAudioFile => 'Archivo de audio';

  @override
  String get desktopBubbleTranslating => 'Traduciendo…';

  @override
  String get desktopBubbleTranslation => 'TRADUCCIÓN';

  @override
  String get desktopBubbleEdited => 'editado';

  @override
  String get desktopBubbleMoreReactions => 'Más reacciones';

  @override
  String get desktopBubbleRoleOwner => 'propietario';

  @override
  String get desktopBubbleRoleAdmin => 'admin';

  @override
  String get desktopBubbleRoleMod => 'mod';

  @override
  String get desktopBubbleSpeed => 'Velocidad de reproducción';

  @override
  String get desktopSpotlightGoChats => 'Ir a los chats';

  @override
  String get desktopSpotlightGoRooms => 'Ir a las salas';

  @override
  String get desktopSpotlightGoContacts => 'Ir a los contactos';

  @override
  String get desktopSpotlightGoCalls => 'Ir a las llamadas';

  @override
  String get desktopSpotlightSelect => 'seleccionar';

  @override
  String get desktopSpotlightOpen => 'abrir';

  @override
  String get desktopSpotlightClose => 'cerrar';

  @override
  String get desktopSpotlightRoom => 'Sala';

  @override
  String get desktopSpotlightMessage => 'Mensaje';

  @override
  String get desktopSpotlightCommand => 'Comando';

  @override
  String get desktopComposerCancelRec => 'Cancelar la grabación';

  @override
  String desktopComposerRecording(Object time) {
    return 'Grabando  $time';
  }

  @override
  String get desktopComposerSendVoice => 'Enviar el mensaje de voz';

  @override
  String get desktopComposerAttach => 'Adjuntar';

  @override
  String get desktopComposerEmoji => 'Emojis y pegatinas';

  @override
  String get desktopComposerRecordVoice => 'Grabar un mensaje de voz';

  @override
  String get desktopComposerVoiceUnsupported => 'No se pueden grabar mensajes de voz en este ordenador.';

  @override
  String get desktopComposerEnterSends => 'Enter envía · Shift+Enter salta de línea';

  @override
  String get desktopComposerEnterNewline => 'Enter salta de línea · Shift+Enter envía';

  @override
  String get desktopComposerEditing => 'Edición';

  @override
  String desktopComposerReplyTo(Object name) {
    return 'Respuesta · $name';
  }

  @override
  String get desktopComposerCancelAction => 'Cancelar';

  @override
  String get desktopComposerSendHint => 'Enviar · Enter\nClic derecho para enviar más tarde';

  @override
  String get desktopComposerWriteFirst => 'Escribe primero un mensaje';

  @override
  String desktopComposerToTopic(Object title) {
    return 'al tema «$title»';
  }

  @override
  String get desktopShortcutsNavigation => 'Navegación';

  @override
  String get desktopShortcutsTabs => 'Chats · Salas · Llamadas · Contactos';

  @override
  String get desktopShortcutsSearchAll => 'Buscar en chats y mensajes';

  @override
  String get desktopShortcutsPrevNext => 'Chat anterior / siguiente';

  @override
  String get desktopShortcutsInChat => 'En una conversación';

  @override
  String get desktopShortcutsFindHere => 'Buscar en esta conversación';

  @override
  String get desktopShortcutsSend => 'Enviar (configurable)';

  @override
  String get desktopShortcutsNewline => 'Salto de línea';

  @override
  String get desktopShortcutsPaste => 'Pegar una imagen del portapapeles';

  @override
  String get desktopShortcutsApp => 'Aplicación';

  @override
  String get desktopShortcutsThisHelp => 'Esta ayuda';

  @override
  String get desktopShortcutsCloseWindow => 'Cerrar la ventana o la búsqueda';

  @override
  String get desktopShortcutsTray => 'Minimizar a la bandeja';

  @override
  String get desktopShortcutsTitle => 'Atajos de teclado';

  @override
  String get desktopShortcutsUnread => 'Chat no leído anterior / siguiente';

  @override
  String get desktopShortcutsFolders => 'Carpeta anterior / siguiente';

  @override
  String get desktopShortcutsMute => 'Silenciar / activar el sonido del chat';

  @override
  String get desktopShortcutsCloseChat => 'Cerrar el panel y después el chat';

  @override
  String get desktopChatMutedToast => 'Chat silenciado';

  @override
  String get desktopChatUnmutedToast => 'Sonido del chat activado';

  @override
  String get desktopChatsFolderReadAll => 'Marcar todo como leído';

  @override
  String get desktopMediaCancelSend => 'Cancelar el envío';

  @override
  String get desktopMenuRetrySend => 'Reintentar envío';

  @override
  String get desktopVoiceNotSent => 'Mensaje de voz no enviado';

  @override
  String get desktopContactsGlobalSearch => 'Búsqueda global';

  @override
  String get desktopSettingsNetworkSubtitle => 'Proxy, Tor y rutas alternativas a los servidores';

  @override
  String get desktopSettingsNetworkKeywords => 'red, proxy, socks, tor, orbot, vpn, bloqueo, espejo, sin internet, conexión';

  @override
  String get desktopNetworkOpen => 'Configurar la red…';

  @override
  String get desktopProxyLinkTitle => '¿Usar este proxy?';

  @override
  String desktopProxyLinkBody(String host) {
    return 'Cuando los servidores de Secretly no estén accesibles directamente, la app pasará por $host. El dueño del proxy no ve el contenido, pero sí que usas Secretly.';
  }

  @override
  String get desktopProxyLinkUse => 'Usar';

  @override
  String get desktopCallsFilterMissed => 'Perdidas';

  @override
  String desktopChatsMissedCalls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count llamadas perdidas',
      one: '$count llamada perdida',
    );
    return '$_temp0';
  }

  @override
  String get desktopOwnDeviceRemoved => 'Este dispositivo se desconectó de tu cuenta. Aquí ya no llegan mensajes nuevos. Los chats del dispositivo se conservan.';

  @override
  String get desktopThreadMessageGone => 'Mensaje no encontrado: puede que se haya eliminado';

  @override
  String desktopThreadPinnedOf(int index, int total) {
    return 'Fijado $index de $total';
  }

  @override
  String get desktopSendSpoilerOn => 'Ocultar con spoiler';

  @override
  String get desktopSendSpoilerOff => 'Quitar spoiler';

  @override
  String get desktopSendViewOnceOn => 'Ver una vez';

  @override
  String get desktopSendViewOnceOff => 'Vista normal';

  @override
  String get desktopSendCaptionAbove => 'Texto encima del contenido';

  @override
  String get desktopSendCaptionBelow => 'Texto debajo del contenido';

  @override
  String get desktopMediaSending => 'Enviando…';

  @override
  String desktopMediaSendingOf(Object total) {
    return 'Enviando… · $total';
  }

  @override
  String get desktopMediaRetryDownload => 'Reintentar la descarga';

  @override
  String get desktopMediaImage => 'Imagen';

  @override
  String desktopMediaDownloading(Object size) {
    return 'Descargando… · $size';
  }

  @override
  String get desktopMediaDownload => 'Descargar';

  @override
  String get desktopSendAsMedia => 'Enviar como medios';

  @override
  String get desktopSendAsFiles => 'Enviar como archivos';

  @override
  String get desktopSendUngroup => 'No agrupar';

  @override
  String get desktopSendGroup => 'Agrupar';

  @override
  String get desktopSendAddFiles => 'Añadir archivos…';

  @override
  String get desktopSendDropHere => 'Suelta para añadir';

  @override
  String get desktopSendCloseEsc => 'Cerrar · Esc';

  @override
  String desktopSendToDestination(Object destination) {
    return 'a «$destination»';
  }

  @override
  String get desktopSendCaptionHint => 'Añadir un pie…';

  @override
  String get desktopSendEmoji => 'Emojis';

  @override
  String get desktopSendRemove => 'Quitar';

  @override
  String get desktopSendEnter => 'Enviar · Enter';

  @override
  String get desktopSendShiftEnter => 'Enviar · Shift+Enter';

  @override
  String get desktopCallCtlShareStop => 'Detener la pantalla compartida';

  @override
  String get desktopCallCtlShare => 'Compartir pantalla';

  @override
  String desktopAbsenceDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '$count día',
    );
    return '$_temp0';
  }

  @override
  String desktopAbsencePastFanout(Object days) {
    return 'Este ordenador lleva $days sin conectarse. En ese tiempo los remitentes dejaron de cifrar mensajes para él, y parte del historial no llegará aquí. En el teléfono está intacto: abre allí los chats que necesites y el historial reciente se sincronizará.';
  }

  @override
  String desktopAbsenceWithinWindow(Object days) {
    return 'Este ordenador lleva $days sin conectarse. Los mensajes se guardan una semana en el servidor, así que algunos pueden no haberse conservado para él. En el teléfono están intactos.';
  }

  @override
  String get desktopAbsenceGotIt => 'Entendido';

  @override
  String get desktopNavContacts => 'Contactos';

  @override
  String get desktopChatNotFound => 'No se ha encontrado la conversación';

  @override
  String desktopUnreadTitle(Object count) {
    return 'Secretly — $count sin leer';
  }

  @override
  String get desktopRoomsNone => 'Todavía no hay salas';

  @override
  String get desktopRoomsNoneHint => 'Crea una sala desde el teléfono: aparecerá aquí automáticamente';

  @override
  String get desktopRoomsPickOne => 'Elige una sala a la izquierda';

  @override
  String get desktopScheduleTitle => 'Enviar más tarde';

  @override
  String get desktopScheduleInHour => 'Dentro de una hora';

  @override
  String get desktopScheduleTonight => 'Hoy a las 19:00';

  @override
  String get desktopScheduleTomorrow => 'Mañana a las 9:00';

  @override
  String get desktopScheduleInWeek => 'Dentro de una semana';

  @override
  String desktopScheduleTodayAt(Object time) {
    return 'hoy a las $time';
  }

  @override
  String desktopScheduleTomorrowAt(Object time) {
    return 'mañana a las $time';
  }

  @override
  String desktopScheduleOnAt(Object date, Object time) {
    return '$date a las $time';
  }

  @override
  String get desktopScheduleHint => 'El mensaje se enviará solo a la hora elegida: incluso con la ventana cerrada, saldrá en el siguiente arranque.';

  @override
  String get desktopSchedulePickTime => 'Elegir la hora…';

  @override
  String get desktopDevicesSearching => 'Buscando dispositivos…';

  @override
  String get desktopDevicesNoCameras => 'No se han encontrado cámaras. Puede que la aplicación no tenga acceso en los ajustes del sistema.';

  @override
  String get desktopDevicesNoMics => 'No se han encontrado micrófonos. Puede que la aplicación no tenga acceso en los ajustes del sistema.';

  @override
  String get desktopDevicesOutputHint => 'A dónde sale el sonido se elige dentro de la llamada, con el chevrón junto a «Micrófono». Ahí mismo la aplicación cambia sola a los auriculares cuando se conectan.';

  @override
  String get desktopDevicesSystemDefault => 'Según el sistema';

  @override
  String get desktopRailSettings => 'Ajustes   Cmd ,';

  @override
  String get desktopRailConnected => 'Conectado';

  @override
  String get desktopRailConnecting => 'Conectando…';

  @override
  String get desktopRailOffline => 'Sin conexión';

  @override
  String desktopRailProfile(Object status) {
    return 'Perfil   Cmd P   ·   $status';
  }

  @override
  String get desktopEmojiSmileys => 'Caritas y emociones';

  @override
  String get desktopEmojiPeople => 'Personas y cuerpo';

  @override
  String get desktopEmojiNature => 'Naturaleza';

  @override
  String get desktopEmojiFood => 'Comida y bebida';

  @override
  String get desktopEmojiTravel => 'Viajes';

  @override
  String get desktopEmojiActivities => 'Actividades';

  @override
  String get desktopEmojiObjects => 'Objetos';

  @override
  String get desktopEmojiSymbols => 'Símbolos';

  @override
  String get desktopEmojiFlags => 'Banderas';

  @override
  String get desktopEmojiOther => 'Otros';

  @override
  String get desktopLockedTitle => 'Secretly está bloqueado';

  @override
  String get desktopLockedTouchIdPrompt => 'Confirma tu identidad con Touch ID para continuar.';

  @override
  String get desktopLockedPasswordPrompt => 'Confirma con la contraseña del dispositivo para continuar.';

  @override
  String get desktopLockedUnlock => 'Desbloquear';

  @override
  String get desktopLockedWaiting => 'Esperando confirmación…';

  @override
  String get desktopLockedFailed => 'No se pudo confirmar tu identidad.';

  @override
  String get desktopLockedNoService => 'El servicio de identidad no está disponible en este ordenador. Reinicia Secretly o el ordenador. Si no ayuda, escribe a soporte desde el teléfono.';

  @override
  String get desktopEmojiTabEmoji => 'Emojis';

  @override
  String get desktopEmojiTabStickers => 'Stickers';

  @override
  String get desktopEmojiRecents => 'Recientes';

  @override
  String get desktopEmojiNothingFound => 'No se encontró nada';

  @override
  String get desktopEmojiSearchHint => 'Buscar emojis';

  @override
  String get desktopStickersSearchHint => 'Buscar stickers';

  @override
  String get desktopGifSearchHint => 'Buscar GIF';

  @override
  String get desktopGifUnavailable => 'Los GIF no están disponibles en esta ventana';

  @override
  String get desktopStickerPacksSoon => 'Packs de stickers muy pronto';

  @override
  String get desktopCallFullscreen => 'Pantalla completa';

  @override
  String get desktopCallPinWindow => 'Mantener encima de otras ventanas';

  @override
  String get desktopCallUnpinWindow => 'Dejar de mantener encima';

  @override
  String get desktopCallsOwnWindow => 'Llamada en una ventana aparte';

  @override
  String get desktopCallsOwnWindowHint => 'La llamada se abre en su propia ventana: puedes moverla a otra pantalla o mantenerla encima de otras apps.';

  @override
  String get desktopCallExitFullscreen => 'Salir de pantalla completa';

  @override
  String get desktopCallDialing => 'Llamando…';

  @override
  String get desktopCallEnded => 'Finalizada';

  @override
  String desktopCallEncryptedFor(Object duration) {
    return 'Cifrada · $duration';
  }

  @override
  String get desktopCallReturn => 'Volver';

  @override
  String get desktopCallInProgress => 'Llamada en curso';

  @override
  String desktopCallInProgressWith(Object title) {
    return 'Llamada en curso · $title';
  }

  @override
  String get desktopCallAnswer => 'Responder';

  @override
  String get desktopCallAnswerVideo => 'Responder con vídeo';

  @override
  String get desktopCallAnswerText => 'Por texto';

  @override
  String get desktopTimeYesterday => 'ayer';

  @override
  String get desktopForwardTitle => 'Reenviar a…';

  @override
  String get desktopForwardSearchHint => 'Buscar chat o sala';

  @override
  String get desktopForwardNoChats => 'No hay chats disponibles';

  @override
  String get desktopForwardKindDirect => 'Chat directo';

  @override
  String get desktopContactsSearchHint => 'Buscar contactos';

  @override
  String get desktopContactsEmpty => 'Aún no hay nadie. Añade un contacto por ID o enlace de invitación.';

  @override
  String desktopContactsNothingFor(Object query) {
    return 'No se encontró nada para «$query».';
  }

  @override
  String get desktopContactsPick => 'Elige un contacto';

  @override
  String get desktopContactsCardRight => 'La ficha aparecerá a la derecha.';

  @override
  String get desktopContactsWrite => 'Enviar mensaje';

  @override
  String get desktopVideoTitle => 'Vídeo';

  @override
  String get desktopViewerCloseEsc => 'Cerrar  Esc';

  @override
  String get desktopVideoPlayFailed => 'No se pudo reproducir el vídeo';

  @override
  String get desktopKeySpace => 'Espacio';

  @override
  String get desktopWindowMinimize => 'Minimizar';

  @override
  String get desktopWindowMaximize => 'Maximizar';

  @override
  String get desktopWindowClose => 'Cerrar';

  @override
  String get desktopWindowBack => 'Atrás';

  @override
  String get desktopWindowForward => 'Adelante';

  @override
  String get desktopSearchEverything => 'Chats, personas, mensajes, archivos';

  @override
  String get desktopUnitB => 'B';

  @override
  String get desktopUnitKb => 'KB';

  @override
  String get desktopUnitMb => 'MB';

  @override
  String get desktopUnitGb => 'GB';

  @override
  String get desktopUnitTb => 'TB';

  @override
  String get desktopSyncDone => 'Sincronizado';

  @override
  String get desktopSyncSyncing => 'Sincronizando…';

  @override
  String desktopSyncLoadingMessages(int count) {
    return 'Cargando mensajes · $count';
  }

  @override
  String get desktopSyncReconnecting => 'Reconectando…';

  @override
  String get desktopDetailsShare => 'Compartir';

  @override
  String get desktopDetailsHide => 'Ocultar';

  @override
  String get desktopDetailsMore => 'Más';

  @override
  String get desktopDetailsChangeCover => 'Cambiar portada';

  @override
  String desktopDetailsFrame(Object name) {
    return 'Marco «$name»';
  }

  @override
  String get desktopApply => 'Aplicar';

  @override
  String get desktopAccentAppliesTo => 'Botones, selecciones y anillos. La burbuja conserva su propio estilo: se elige más abajo.';

  @override
  String get desktopTranslateUnknownSource => 'No se pudo detectar el idioma del mensaje';

  @override
  String get desktopTranslateUnsupported => 'El traductor del sistema no conoce este par de idiomas';

  @override
  String get desktopTranslateNeedsDownload => 'El idioma no está descargado. Ajustes del Sistema → General → Idioma y región → Idiomas de traducción';

  @override
  String get desktopTranslateFailed => 'No se pudo traducir';

  @override
  String get desktopNewChatSearchHint => 'Buscar en contactos';

  @override
  String get desktopNewChatNoContacts => 'Aún no hay contactos';

  @override
  String get desktopNewChatNobodyFound => 'No se encontró a nadie';

  @override
  String get desktopMentionEveryone => 'Todos los participantes';

  @override
  String get desktopMentionAdmins => 'Administradores';

  @override
  String get desktopMentionEveryoneHint => 'Llamar a todos en la sala';

  @override
  String get desktopMentionAdminsHint => 'Llamar al propietario y a los administradores';

  @override
  String desktopClearForPeer(Object name) {
    return 'Borrar también el historial de $name';
  }

  @override
  String get desktopClearForPeerHint => 'Los mensajes desaparecerán en su dispositivo y en todos los tuyos. Esto no se puede deshacer.';

  @override
  String get desktopRoomClearForAll => 'También para todos los miembros de la sala';

  @override
  String get desktopRoomClearForAllHint => 'Los mensajes también desaparecerán para los demás. No se puede deshacer.';

  @override
  String get desktopGifNoKey => 'GIF no disponibles: compilación sin clave de GIPHY';

  @override
  String get desktopGifConnectionLost => 'Se perdió la conexión. Inténtalo de nuevo';

  @override
  String get desktopNotesHint => 'Qué recordar de esta conversación…';

  @override
  String get desktopNotesPrivate => 'Solo tú lo ves. No se envía, no aparece en la conversación y no entra en la copia de seguridad: vive en este ordenador, en la misma base cifrada que los mensajes.';

  @override
  String get desktopEmojiSearchShort => 'Buscar emojis…';

  @override
  String get desktopNotifOpen => 'Abrir';

  @override
  String get desktopLinkPreviewLoading => 'Vista previa del enlace…';

  @override
  String get desktopLinkPreviewOff => 'Sin vista previa';

  @override
  String get desktopDropToSend => 'Suelta para enviar';

  @override
  String get desktopDropEncrypted => 'Los archivos se cifran antes de enviarse';

  @override
  String get desktopDetailsPickChat => 'Elige un chat';

  @override
  String get desktopDetailsEmptyHint => 'Los datos de la persona o la sala\naparecerán aquí.';

  @override
  String get desktopMemberWrite => 'Escribir';

  @override
  String get desktopShowPanel => 'Mostrar el panel';

  @override
  String get desktopHidePanel => 'Ocultar el panel';

  @override
  String get desktopNotifOff => 'Las notificaciones están desactivadas';

  @override
  String get desktopSettingsSearchHint => 'Buscar un ajuste';

  @override
  String get desktopUnlockPrompt => 'Desbloquear Secretly';

  @override
  String get desktopEnableLockPrompt => 'Confirma para activar el bloqueo de Secretly';

  @override
  String get desktopRoomsNoneHintDot => 'Crea una sala desde el teléfono: aparecerá aquí sola.';

  @override
  String get desktopSplashLoading => 'Cargando el perfil…';

  @override
  String get desktopStartupFailedTitle => 'No se pudo iniciar Secretly';

  @override
  String get desktopStartupFailedBody => 'Inténtalo de nuevo. Si vuelve a ocurrir, el registro de inicio ayudará a encontrar la causa.';

  @override
  String get desktopStartupSlowTitle => 'El inicio está tardando más de lo habitual';

  @override
  String get desktopStartupSlowBody => 'Puedes seguir esperando o empezar de nuevo.';

  @override
  String get desktopStartupRetry => 'Reintentar';

  @override
  String get desktopStartupOpenLogs => 'Abrir carpeta de registros';

  @override
  String get desktopOutgoingOnePhoto => 'Foto';

  @override
  String get desktopOutgoingOneVideo => 'Vídeo';

  @override
  String get desktopOutgoingOneAudio => 'Audio';

  @override
  String get desktopOutgoingOneFile => 'Archivo';

  @override
  String get desktopMenuSettings => 'Ajustes…';

  @override
  String get desktopMenuEdit => 'Edición';

  @override
  String get desktopMenuUndo => 'Deshacer';

  @override
  String get desktopMenuRedo => 'Rehacer';

  @override
  String get desktopMenuCut => 'Cortar';

  @override
  String get desktopMenuPaste => 'Pegar';

  @override
  String get desktopMenuSelectAll => 'Seleccionar todo';

  @override
  String get desktopMenuView => 'Visualización';

  @override
  String get desktopMenuWindow => 'Ventana';

  @override
  String get desktopMenuHelp => 'Ayuda';

  @override
  String get desktopMenuWebsite => 'Sitio web de Secretly';

  @override
  String get desktopContactsAddHint => 'ID de Secretly o enlace de invitación';

  @override
  String get desktopContactsAdded => 'Contacto añadido';

  @override
  String get desktopContactsRenamed => 'Nombre guardado';

  @override
  String get desktopMenuCheckUpdates => 'Buscar actualizaciones…';

  @override
  String get desktopNotifBlockedTitle => 'El sistema no muestra las notificaciones de Secretly';

  @override
  String get desktopNotifBlockedBody => 'Los interruptores de abajo siguen funcionando, pero no se mostrará nada: el sistema bloquea las notificaciones de esta app. La ventana suele estar oculta, y una notificación es la única forma de enterarse de un mensaje nuevo.';

  @override
  String get desktopNotifBlockedAction => 'Abrir Ajustes del Sistema';

  @override
  String get backupPwRequirements => 'Al menos 8 caracteres ASCII, una letra mayúscula y un carácter especial. Sin espacios al principio ni al final.';

  @override
  String backupPwTooShort(int count) {
    return 'La contraseña debe tener al menos $count caracteres.';
  }

  @override
  String backupPwTooLong(int count) {
    return 'La contraseña no debe superar los $count caracteres.';
  }

  @override
  String get backupPwNonAscii => 'Usa solo letras latinas, dígitos y símbolos ASCII.';

  @override
  String get backupPwOuterSpace => 'Quita los espacios al principio o al final de la contraseña.';

  @override
  String get backupPwNeedUpper => 'Añade al menos una letra mayúscula A-Z.';

  @override
  String get backupPwNeedSpecial => 'Añade al menos un carácter especial, por ejemplo !, # o ?.';

  @override
  String get desktopAuthGateTitle => 'Secretly en este ordenador';

  @override
  String get desktopAuthGateSubtitle => 'Elige cómo iniciar sesión';

  @override
  String get desktopAuthPhoneTitle => 'Entrar con el teléfono';

  @override
  String get desktopAuthPhoneBody => 'Si ya tienes Secretly en el teléfono. Los chats y contactos se trasladarán aquí.';

  @override
  String get desktopAuthCreateTitle => 'Crear una cuenta nueva';

  @override
  String get desktopAuthCreateBody => 'Una cuenta solo en este ordenador. La suscripción solo puede contratarse en la app del teléfono.';

  @override
  String get desktopAuthRestoreTitle => 'Restaurar';

  @override
  String get desktopAuthRestoreBody => 'Desde un kit de recuperación o desde una copia en el servidor.';

  @override
  String get desktopAuthBack => 'Atrás';

  @override
  String get desktopAuthNameTitle => '¿Cómo te llamas?';

  @override
  String get desktopAuthNameBody => 'Las personas a las que escribas verán este nombre. Puedes cambiarlo cuando quieras.';

  @override
  String get desktopAuthCreating => 'Creando la cuenta…';

  @override
  String desktopAuthCreateFailed(Object error) {
    return 'No se ha podido crear la cuenta: $error';
  }

  @override
  String get desktopAuthCheckClock => 'Comprueba el reloj del ordenador: si va desfasado, el servidor rechaza la petición.';

  @override
  String get desktopAuthKitTitle => 'Guarda tu kit de recuperación';

  @override
  String get desktopAuthKitBody => 'Es la única forma de recuperar la cuenta si el ordenador se rompe o se pierde. Secretly no tiene correo ni número de teléfono: sin el kit nadie puede restaurar la cuenta, nosotros tampoco.';

  @override
  String get desktopAuthKitAction => 'Crear el kit de recuperación';

  @override
  String get desktopAuthKitSaved => 'Kit guardado. Ya se puede restaurar la cuenta.';

  @override
  String get desktopAuthContinue => 'Continuar';

  @override
  String get desktopAuthKitOptionTitle => 'Tengo un kit de recuperación';

  @override
  String get desktopAuthKitOptionBody => 'La vía más sencilla: el kit ya contiene tu Secretly ID.';

  @override
  String get desktopAuthKitPasteHint => 'Pega el contenido del kit';

  @override
  String get desktopAuthServerOptionTitle => 'Copia en el servidor';

  @override
  String get desktopAuthServerOptionBody => 'Necesitarás tu Secretly ID y la contraseña de la copia.';

  @override
  String get desktopAuthRestoring => 'Restaurando…';

  @override
  String desktopAuthRestoreFailed(Object error) {
    return 'No se ha podido restaurar: $error';
  }

  @override
  String get desktopAuthBackupNotFound => 'No hay ninguna copia en el servidor para este Secretly ID.';

  @override
  String get desktopGeneralLaunchAtLogin => 'Abrir al iniciar sesión';

  @override
  String get desktopGeneralLaunchAtLoginOn => 'Secretly se abre solo y sigue recibiendo mensajes';

  @override
  String get desktopGeneralLaunchAtLoginOff => 'Mientras Secretly no esté abierto, los mensajes no llegan a este ordenador';

  @override
  String get desktopGeneralLaunchNeedsApproval => 'El inicio automático está desactivado en Ajustes del Sistema, en «Ítems de inicio»';

  @override
  String get desktopA11yStatusSending => 'Enviando';

  @override
  String get desktopA11yStatusScheduled => 'Programado';

  @override
  String get desktopA11yStatusSent => 'Enviado';

  @override
  String get desktopA11yStatusDelivered => 'Entregado';

  @override
  String get desktopA11yStatusRead => 'Leído';

  @override
  String get desktopA11yStatusFailed => 'No enviado';

  @override
  String get desktopA11yVoiceProgress => 'Reproducción del mensaje de voz';

  @override
  String get desktopViewerPagePrev => 'Página anterior';

  @override
  String get desktopViewerPageNext => 'Página siguiente';

  @override
  String get desktopReactionsMore => 'Más emojis';

  @override
  String get desktopReactionsCollapse => 'Contraer';

  @override
  String get desktopThreadScrollToBottom => 'Ir a los mensajes más recientes';

  @override
  String get desktopViewerPrev => 'Anterior';

  @override
  String get desktopViewerNext => 'Siguiente';

  @override
  String get desktopA11yPlay => 'Reproducir';

  @override
  String get desktopA11yPause => 'Pausa';

  @override
  String get desktopA11yAudioProgress => 'Reproducción';

  @override
  String get desktopPlayerClose => 'Cerrar reproductor';

  @override
  String get desktopPlayerOpenSource => 'Ir al mensaje';

  @override
  String desktopPlayerNowPlaying(String title) {
    return 'Reproduciendo: $title';
  }

  @override
  String get desktopPlayerPrevious => 'Anterior';

  @override
  String get desktopPlayerNext => 'Siguiente';

  @override
  String get desktopPlayerMore => 'Más en este chat';

  @override
  String get desktopPlayerSpeed => 'Velocidad de reproducción';

  @override
  String get desktopPlayerSpeedNormal => 'Normal';

  @override
  String get desktopPlayerVolume => 'Volumen';

  @override
  String get desktopUpdateNow => 'Actualizar';

  @override
  String desktopUpdateAvailable(String version) {
    return 'Versión $version disponible';
  }

  @override
  String desktopUpdateDownloading(int percent) {
    return 'Descargando $percent %';
  }

  @override
  String get desktopUpdateVerifying => 'Verificando…';

  @override
  String get desktopUpdateInstalling => 'Instalando…';

  @override
  String get desktopUpdateManual => 'Descargar del sitio';

  @override
  String get desktopUpdateFailedHint => 'No se pudo instalar la actualización automáticamente. El instalador está en nuestro sitio web.';

  @override
  String get desktopCallExpand => 'Ampliar la llamada';

  @override
  String get desktopCallMinimiseHint => 'Minimizar a una miniventana';

  @override
  String get desktopCallOpenChat => 'Minimizar la llamada y abrir el chat';

  @override
  String get desktopCallScreenShareFailed => 'No se pudo compartir la pantalla';

  @override
  String get desktopCallScreenShareFailedMac => 'No se pudo compartir la pantalla. Permite a Secretly grabar la pantalla: Ajustes del Sistema → Privacidad y seguridad → Grabación de pantalla';

  @override
  String get desktopCallMediaCameraUnavailable => 'La cámara no está disponible: otra app la está usando o falta el permiso en los ajustes del sistema';

  @override
  String get desktopCallMediaMicUnavailable => 'El micrófono no está disponible: revisa el permiso en los ajustes del sistema';

  @override
  String get desktopCallMediaScreenStopped => 'Se detuvo el uso compartido de pantalla';

  @override
  String desktopCallMediaProblem(String detail) {
    return 'Problema de audio o vídeo: $detail';
  }

  @override
  String desktopCallEndedAfter(String duration) {
    return 'Llamada finalizada · $duration';
  }

  @override
  String desktopCallDirectWith(String name) {
    return 'En llamada · $name';
  }

  @override
  String get desktopCallLeaveFailed => 'No se pudo salir de la llamada: el servidor no respondió. Inténtalo de nuevo.';

  @override
  String get desktopCallRemoveParticipant => 'Quitar de la llamada';

  @override
  String desktopCallRemoveParticipantTitle(String name) {
    return '¿Quitar a $name de la llamada?';
  }

  @override
  String get desktopCallRemoveParticipantBody => 'Saldrá de la llamada. Podrá volver uniéndose de nuevo.';

  @override
  String get desktopCallRemoveFailed => 'No se pudo quitar de la llamada';

  @override
  String get desktopCallLeaveTitle => '¿Salir de la llamada?';

  @override
  String get desktopCallEndForAll => 'Terminar la llamada para todos';

  @override
  String get desktopCallEndForAllHint => 'Los demás también saldrán de la llamada.';

  @override
  String get desktopCallEndForAllFailed => 'No se pudo terminar la llamada para todos';

  @override
  String get desktopCallToggleFailed => 'No se pudo cambiar: el servidor no respondió. Inténtalo de nuevo.';

  @override
  String get desktopDiagTitle => 'Diagnóstico de entrega';

  @override
  String get desktopDiagHint => 'Qué mirar cuando los mensajes no llegan y qué enviarnos';

  @override
  String get desktopDiagQueues => 'COLAS';

  @override
  String get desktopDiagOutbox => 'Esperando para enviarse';

  @override
  String get desktopDiagStuck => 'Atascados al llegar';

  @override
  String get desktopDiagReceipts => 'Acuses en cola';

  @override
  String get desktopDiagNothingStuck => 'Nada está atascado';

  @override
  String get desktopDiagConditions => 'CONDICIONES DE ENTREGA';

  @override
  String get desktopDiagClockOk => 'El reloj del equipo coincide con el servidor';

  @override
  String desktopDiagClockSkew(Object delta) {
    return 'El reloj del equipo está desviado $delta: el servidor puede rechazar';
  }

  @override
  String get desktopDiagCopy => 'Copiar para soporte';

  @override
  String get desktopAppearanceTextSize => 'Tamaño del texto';

  @override
  String get desktopThreadGoToDate => 'Ir a la fecha';

  @override
  String get desktopHotkeyGlobalShow => 'Mostrar Secretly desde cualquier sitio';

  @override
  String get desktopHotkeyGlobalHint => 'Desactivado por defecto: el atajo es de todo el sistema y se lo quitaría a otra aplicación';

  @override
  String get desktopHotkeyGlobalTaken => 'Otra aplicación ya usa este atajo';

  @override
  String get desktopTrayOpen => 'Abrir Secretly';

  @override
  String desktopTrayUnread(int count) {
    return '$count sin leer';
  }

  @override
  String get desktopTrayMute => 'Silenciar notificaciones';

  @override
  String get desktopTrayMuteHour => 'Durante 1 hora';

  @override
  String get desktopTrayMuteEightHours => 'Durante 8 horas';

  @override
  String get desktopTrayMuteForever => 'Hasta que las vuelva a activar';

  @override
  String get desktopTrayUnmute => 'Reactivar notificaciones';

  @override
  String desktopTrayMutedUntil(String time) {
    return 'Silenciado hasta las $time';
  }

  @override
  String get desktopTrayQuit => 'Salir de Secretly';

  @override
  String get desktopTrayHintTitle => 'Secretly sigue funcionando en segundo plano';

  @override
  String get desktopTrayHintBody => 'Los mensajes y las llamadas seguirán llegando. El icono está junto al reloj: fíjalo para tenerlo siempre a la vista.';

  @override
  String get desktopDevicesMicrophone => 'Micrófono';

  @override
  String get desktopDevicesSpeakers => 'Altavoces y auriculares';

  @override
  String get desktopDevicesNoSpeakers => 'No se encontraron altavoces ni auriculares';

  @override
  String get desktopDevicesCamera => 'Cámara';

  @override
  String get desktopCallsSystemTitle => 'Sistema';

  @override
  String get desktopCallsSystemSound => 'Ajustes de sonido del sistema';

  @override
  String get desktopCallsSystemSoundHint => 'Volumen, dispositivo predeterminado y acceso al micrófono';

  @override
  String get desktopCallsOpenSystem => 'Abrir';

  @override
  String get desktopMicLevel => 'Nivel del micrófono';

  @override
  String get desktopMicLevelHint => 'Di algo: la barra debería moverse. El micrófono solo está activo mientras esta sección está abierta, y el sonido no va a ninguna parte.';

  @override
  String get desktopMicNeedsAccess => 'La aplicación aún no tiene permiso para usar el micrófono.';

  @override
  String get desktopMicAllow => 'Permitir';

  @override
  String get desktopMicNoAccess => 'No hay acceso al micrófono. Permítelo en los ajustes del sistema.';

  @override
  String get desktopMicOpenFailed => 'No se pudo abrir el micrófono. Puede que otra aplicación lo esté usando o que el acceso esté bloqueado.';

  @override
  String get desktopMicSystemFallback => 'No se pudo abrir el micrófono elegido para la prueba: se muestra el micrófono del sistema.';

  @override
  String get desktopMediaOpenPrivacy => 'Abrir ajustes';

  @override
  String get desktopMicTest => 'Probar el micrófono';

  @override
  String get desktopMicTestHint => 'Graba 5 segundos y los reproduce por los altavoces elegidos.';

  @override
  String get desktopMediaCheck => 'Probar';

  @override
  String get desktopMediaCheckStop => 'Detener';

  @override
  String desktopMicTestRecording(int seconds) {
    return 'Grabando: habla… $seconds s';
  }

  @override
  String get desktopMicTestPlaying => 'Reproduciendo la grabación…';

  @override
  String get desktopMediaPlaybackFailed => 'No se pudo reproducir el sonido.';

  @override
  String get desktopMediaPlaybackSystemOnly => 'El sonido se reprodujo en el dispositivo predeterminado del sistema: no se pudo abrir el elegido para la prueba.';

  @override
  String get desktopMediaBusyInCall => 'Hay una llamada en curso: las pruebas están desactivadas para no molestar.';

  @override
  String get desktopSpeakerTest => 'Probar los altavoces';

  @override
  String get desktopSpeakerTestHint => 'Un breve tono en el dispositivo elegido.';

  @override
  String get desktopSpeakerTestPlaying => 'Sonando…';

  @override
  String get desktopCameraPreview => 'Probar la cámara';

  @override
  String get desktopCameraPreviewHint => 'La cámara solo se enciende mientras se muestra la vista previa.';

  @override
  String get desktopCameraPreviewShow => 'Mostrar';

  @override
  String get desktopCameraPreviewHide => 'Ocultar';

  @override
  String get desktopCameraPreviewFailed => 'No se pudo encender la cámara. Puede que otra aplicación la esté usando o que el acceso esté bloqueado.';

  @override
  String get desktopCameraMirror => 'Reflejar mi vídeo';

  @override
  String get desktopCameraMirrorHint => 'Solo en tu pantalla, como en un espejo. Los demás te ven como siempre.';

  @override
  String get desktopRingtoneTitle => 'Tono de llamada';

  @override
  String get desktopRingtoneVolume => 'Volumen';

  @override
  String get desktopRingtoneVolumeHint => 'Qué tan fuerte suenan las llamadas entrantes en este ordenador.';

  @override
  String get desktopRingtoneListen => 'Escuchar';

  @override
  String get desktopRingtoneSilent => 'Sin sonido: solo la ventana avisará de la llamada.';

  @override
  String get desktopRoomEditTitle => 'Editar grupo';

  @override
  String get desktopRoomEditName => 'Nombre';

  @override
  String get desktopRoomEditNameHint => 'Nombre del grupo';

  @override
  String get desktopRoomEditNameEmpty => 'Escribe un nombre';

  @override
  String get desktopRoomEditDescription => 'Descripción';

  @override
  String get desktopRoomEditDescriptionHint => 'De qué trata este grupo';

  @override
  String get desktopRoomEditPhotoChoose => 'Elegir foto…';

  @override
  String get desktopRoomEditPhotoRemove => 'Quitar foto';

  @override
  String get desktopRoomEditSaved => 'Grupo actualizado';

  @override
  String get desktopRoomPermissionsMenu => 'Permisos';

  @override
  String get desktopRoomPermissionsTitle => 'Permisos de los miembros';

  @override
  String get desktopRoomPermissionsSaved => 'Permisos guardados';

  @override
  String get desktopRoomPermMembersSection => 'Qué pueden hacer los miembros';

  @override
  String get desktopRoomPermSendText => 'Enviar mensajes';

  @override
  String get desktopRoomPermSendMedia => 'Enviar fotos, vídeos y archivos';

  @override
  String get desktopRoomPermPin => 'Fijar mensajes';

  @override
  String get desktopRoomPermAddMembers => 'Añadir miembros';

  @override
  String get desktopRoomAddMembers => 'Añadir miembros';

  @override
  String get desktopRoomAddMembersSearch => 'Nombre o Secretly ID';

  @override
  String get desktopRoomAddMembersAlready => 'Ya está en la sala';

  @override
  String get desktopRoomAddMembersNone => 'No se encontró a nadie';

  @override
  String get desktopRoomAddMembersNoContacts => 'Aún no hay contactos. Invita a personas con un enlace.';

  @override
  String desktopRoomAddMembersAction(int count) {
    return 'Añadir $count';
  }

  @override
  String desktopRoomMembersAdded(int count) {
    return 'Miembros añadidos: $count';
  }

  @override
  String get desktopRoomInviteLinksMenu => 'Enlaces de invitación';

  @override
  String get desktopRoomAuditLog => 'Acciones recientes';

  @override
  String get desktopRoomAuditLogEmpty => 'Aún no ha pasado nada';

  @override
  String get desktopRoomAuditLogHint => 'Entradas, salidas, roles y ajustes, tal como los ha visto este ordenador.';

  @override
  String get desktopRoomPermChangeInfo => 'Cambiar nombre, foto y descripción';

  @override
  String get desktopRoomPermChangeTag => 'Cambiar su propia etiqueta';

  @override
  String get desktopRoomPermJoinSection => 'Unirse';

  @override
  String get desktopRoomPermApproval => 'Unirse solo con aprobación';

  @override
  String get desktopRoomPermHistory => 'Historial para nuevos miembros';

  @override
  String get desktopRoomPermHistoryHint => 'Los nuevos miembros ven los mensajes enviados antes de unirse';

  @override
  String get desktopRoomPermReactions => 'Reacciones';

  @override
  String get desktopRoomReactionsAll => 'Todas';

  @override
  String get desktopRoomReactionsSome => 'Seleccionadas';

  @override
  String get desktopRoomReactionsNone => 'Ninguna';

  @override
  String get desktopRoomPermSlowMode => 'Modo lento';

  @override
  String get desktopRoomPermSlowModeHint => 'Cada cuánto puede enviar un mensaje cada miembro';

  @override
  String get desktopRoomSlowOff => 'No';

  @override
  String desktopRoomSlowSeconds(int count) {
    return '$count s';
  }

  @override
  String desktopRoomSlowMinutes(int count) {
    return '$count min';
  }

  @override
  String desktopRoomSlowHours(int count) {
    return '$count h';
  }

  @override
  String get desktopRoomDelete => 'Eliminar grupo';

  @override
  String get desktopRoomDeleteTitle => '¿Eliminar el grupo para todos?';

  @override
  String desktopRoomDeleteBody(String title) {
    return '«$title» desaparecerá para todos los miembros junto con sus mensajes. No se puede deshacer.';
  }

  @override
  String get desktopRoomDeleted => 'Grupo eliminado';

  @override
  String get desktopRoomOwnerLeaveTitle => 'Eres el propietario del grupo';

  @override
  String get desktopRoomOwnerLeaveBody => 'Antes de salir, cede el grupo a otro miembro o elimínalo para todos.';

  @override
  String get desktopRoomOwnerLeaveNoMembers => 'No hay nadie más en el grupo: solo se puede eliminar.';

  @override
  String get desktopRoomOwnerLeaveTransfer => 'Ceder y salir';

  @override
  String get desktopComposerSendHintShift => 'Enviar · Shift+Enter\nClic derecho para enviar más tarde';

  @override
  String get desktopWallpaperUseDefault => 'Como en ajustes';

  @override
  String get desktopWallpaperClassic => 'Clásico';

  @override
  String get desktopWallpaperStandard => 'Estándar';

  @override
  String desktopWallpaperProfilePhoto(int n) {
    return 'Foto $n';
  }

  @override
  String get desktopChatWallpaperTitle => 'Fondo del chat';

  @override
  String get desktopChatWallpaperMenu => 'Fondo del chat…';

  @override
  String get desktopChatWallpaperSaved => 'Fondo guardado para este chat';

  @override
  String get desktopWallpaperPremiumOnly => 'Este fondo es de Premium: la suscripción se gestiona en la app del teléfono';

  @override
  String get desktopGeneralStartMinimized => 'Iniciar minimizado';

  @override
  String get desktopGeneralStartMinimizedHint => 'Al iniciar sesión la ventana no se abre: Secretly espera en la bandeja';

  @override
  String get desktopGeneralCloseToTray => 'Cerrar a la bandeja';

  @override
  String get desktopGeneralCloseToTrayOn => 'La X oculta la ventana: los mensajes y llamadas siguen llegando';

  @override
  String get desktopGeneralCloseToTrayOff => 'La X cierra Secretly: no llega nada hasta que lo vuelvas a abrir';

  @override
  String get desktopGeneralLaunchNeedsApprovalWindows => 'El inicio está desactivado en Administrador de tareas → Aplicaciones de arranque: actívalo allí';

  @override
  String get desktopSupportAttachLog => 'Adjuntar registro';

  @override
  String get desktopSupportLogEmpty => 'El registro aún está vacío';

  @override
  String get desktopDevicesAddComputerTitle => 'Otro ordenador';

  @override
  String get desktopDevicesAddComputerHint => 'Los ordenadores se vinculan desde el teléfono. Instala Secretly en el otro ordenador y elige allí «Entrar con el teléfono»; después, en el teléfono abre Ajustes → Dispositivos → «Conectar dispositivo» y escanea el código QR que muestra ese ordenador.';

  @override
  String get desktopSettingsSignOutBodyOnlyDevice => 'Este ordenador es el único dispositivo con esta cuenta. Tras cerrar sesión, la cuenta solo se puede recuperar con el kit de recuperación: sin él nadie puede restaurarla, ni siquiera nosotros. Asegúrate antes de que el kit esté guardado.';

  @override
  String get desktopSettingsSignOutBodyUnknown => 'De este ordenador se eliminarán las conversaciones, las claves y la caché. Si la cuenta está también en otro dispositivo, allí se queda. Si este ordenador es su único dispositivo, la cuenta solo se podrá recuperar con el kit de recuperación.';

  @override
  String desktopPairingRetryIn(Object seconds) {
    return 'Próximo intento en $seconds s';
  }

  @override
  String get desktopKitReadyTitle => 'Tu kit de recuperación está listo';

  @override
  String get desktopKitReadyBody => 'Guárdalo fuera de este ordenador: en una memoria USB, en un gestor de contraseñas o en papel. El kit junto con su contraseña abre la cuenta, así que guárdalos por separado.';

  @override
  String get desktopKitSaveToFile => 'Guardar en un archivo…';

  @override
  String get desktopKitSaveDialogTitle => 'Guardar el kit de recuperación';

  @override
  String desktopKitSavedTo(Object path) {
    return 'Guardado en el archivo: $path';
  }

  @override
  String desktopKitSaveFailed(Object error) {
    return 'No se pudo guardar el archivo: $error';
  }

  @override
  String get desktopKitShowQr => 'Mostrar el código QR y el texto';

  @override
  String get desktopKitSavedElsewhere => 'Guardado de otra forma';

  @override
  String get desktopKitConfirmTitle => '¿Seguro que el kit está guardado?';

  @override
  String get desktopKitConfirmBody => 'Confírmalo solo si copiaste el texto del kit o fotografiaste su código QR y lo guardaste en un lugar seguro fuera de este ordenador. Sin el kit la cuenta no se puede restaurar.';

  @override
  String get desktopKitConfirmYes => 'Sí, está guardado';

  @override
  String get desktopAuthKitConfirmed => 'Confirmaste que el kit está en un lugar seguro. Con él se puede recuperar la cuenta.';

  @override
  String get desktopAboutSourceCode => 'Código fuente';

  @override
  String desktopAboutLicenseLine(Object url) {
    return 'Licencia: GNU AGPL-3.0. Código fuente: $url';
  }

  @override
  String get desktopProfileLinkTitle => '¿Abrir este chat?';

  @override
  String desktopProfileLinkBody(String name, String id) {
    return 'El enlace lleva a una conversación. Contacto: $name ($id).';
  }

  @override
  String desktopProfileLinkBodyUnknown(String id) {
    return 'El enlace lleva a una conversación con el perfil $id.';
  }

  @override
  String get desktopProfileLinkOpen => 'Abrir chat';

  @override
  String desktopUpdateAttemptFailed(String reason) {
    return 'La actualización no se instaló: $reason';
  }

  @override
  String get desktopUpdateFailureDownload => 'no se pudo descargar el archivo';

  @override
  String get desktopUpdateFailureVerification => 'el archivo descargado no superó la verificación y se eliminó sin ejecutarse';

  @override
  String get desktopUpdateFailureLaunch => 'el instalador no se inició';

  @override
  String get desktopUpdateFailureNotInstalled => 'tras el instalador sigue funcionando la versión anterior';

  @override
  String get desktopUpdateRetry => 'Reintentar';

  @override
  String get desktopRestoreTakeOverTitle => 'Este ordenador se convertirá en el dispositivo que hizo la copia';

  @override
  String get desktopRestoreTakeOverBody => 'La copia la hizo otro dispositivo, por ejemplo, tu teléfono. Tras restaurarla, este ordenador ocupará su lugar. Si ese dispositivo sigue en uso, los mensajes llegarán solo a uno de los dos, y el otro puede dejar de descifrar los chats o perder la conexión con el servidor. Restaura así solo si ese dispositivo ya no existe. Para usar el ordenador junto con el teléfono, vuelve atrás y vincúlalo con un código QR.';

  @override
  String get desktopRestoreTakeOverConfirm => 'Restaurar de todos modos';

  @override
  String get desktopServerBackupReplaceTitle => '¿Reemplazar la copia del servidor?';

  @override
  String get desktopServerBackupReplaceBody => 'El servidor guarda una copia por cuenta. Una copia desde este ordenador reemplaza la que hizo tu teléfono u otro dispositivo, y la anterior no se podrá recuperar. Solo incluirá el historial que hay en este ordenador.';

  @override
  String get desktopServerBackupReplaceConfirm => 'Reemplazar';

  @override
  String get desktopBackupAutoPasswordMissing => 'no se ha establecido la contraseña de la copia';

  @override
  String get desktopBackupAutoPasswordWeak => 'la contraseña de la copia ya no cumple los requisitos';

  @override
  String get desktopBackupSetPassword => 'Establecer la contraseña de la copia';

  @override
  String get desktopSupportLogConfirmTitle => '¿Adjuntar el registro?';

  @override
  String desktopSupportLogConfirmBody(String size) {
    return '$size de registros de servicio de la aplicación de los últimos días. Mira lo que contiene antes de adjuntarlo: el registro se enviará al soporte junto con tu mensaje.';
  }

  @override
  String get desktopSupportLogView => 'Ver';

  @override
  String get desktopSupportLogAttachConfirm => 'Adjuntar';

  @override
  String get desktopSupportLogViewTitle => 'Qué contiene el registro';

  @override
  String get desktopDevicesEndNotConfirmed => 'el servidor no lo confirmó. Inténtalo más tarde.';

  @override
  String get desktopPrivacyScreenCaptureTitle => 'Protección contra capturas de pantalla';

  @override
  String get desktopPrivacyScreenCaptureSwitch => 'Ocultar las ventanas de Secretly en capturas y grabaciones de pantalla';

  @override
  String get desktopPrivacyScreenCaptureHint => 'Las capturas, grabaciones y el uso compartido de pantalla —incluido el tuyo propio en las llamadas— no mostrarán el contenido de las ventanas de Secretly. No impide fotografiar la pantalla, y algunas herramientas de captura o versiones del sistema pueden no respetarlo.';

  @override
  String get desktopPrivacyScreenCaptureFailed => 'El sistema no aceptó la protección contra capturas de pantalla.';

  @override
  String get desktopSoundMessagesTitle => 'Sonido de mensajes';

  @override
  String get desktopSoundMessagesHint => 'Suena con las notificaciones de mensajes en este ordenador.';

  @override
  String get desktopSoundMutedNote => 'El sonido está desactivado arriba: el sonido elegido no sonará.';

  @override
  String get desktopSoundInChatTitle => 'Sonido en el chat abierto';

  @override
  String get desktopSoundInChatSwitch => 'Mensajes nuevos en el chat abierto';

  @override
  String get desktopSoundInChatHint => 'Un sonido suave en lugar de una notificación mientras el chat está abierto en la ventana activa.';

  @override
  String get desktopSoundNameBubble => 'Burbuja';

  @override
  String get desktopSoundNameBubbles => 'Burbujas';

  @override
  String get desktopSoundNameDrip => 'Goteo';

  @override
  String get desktopSoundNamePing => 'Ping';

  @override
  String get desktopSoundNameSplash => 'Chapoteo';

  @override
  String get desktopSoundNameDrop => 'Gota';

  @override
  String get desktopSoundNameTone => 'Tono';

  @override
  String get desktopSoundNameKey => 'Tecla';

  @override
  String get desktopSoundNameClick => 'Clic';

  @override
  String get desktopSoundNameSwitch => 'Interruptor';

  @override
  String get desktopSoundNameMelody => 'Melodía';

  @override
  String get desktopSoundNamePulse => 'Pulso';

  @override
  String get desktopSoundNameDefault => 'Predeterminado';

  @override
  String get roomCallE2eeOn => 'Cifrado de extremo a extremo';

  @override
  String get roomCallE2eeOnHint => 'Solo los participantes pueden oír y ver esta llamada, no nuestro servidor.';

  @override
  String get roomCallE2eeConnecting => 'Configurando el cifrado…';

  @override
  String get roomCallE2eeFailed => 'No se pudo activar el cifrado. Este dispositivo no puede unirse a la llamada.';

  @override
  String get roomCallE2eeUnsupported => 'Las llamadas grupales cifradas aún no están disponibles en este dispositivo.';

  @override
  String get roomCallE2eeWaitingKey => 'Esperando la clave';

  @override
  String get roomCallE2eeFailing => 'No se puede descifrar: quizá tiene una versión antigua';

  @override
  String roomCallE2eeUnknownParticipants(int count) {
    return 'Participantes desconocidos sin audio: $count';
  }

  @override
  String get roomCallOpenBanner => 'Sin cifrado de extremo a extremo: nuestro servidor puede ver y oír esta llamada';

  @override
  String get roomCallJoinOpenTitle => '¿Unirse a una llamada sin cifrado?';

  @override
  String get roomCallJoinOpenBody => 'Esta llamada no tiene cifrado de extremo a extremo: se inició en una versión antigua de Secretly. Nuestro servidor puede verla y oírla.';

  @override
  String get roomCallJoinOpenAction => 'Unirse de todos modos';

  @override
  String get roomCallStartChoiceTitle => '¿Iniciar una llamada cifrada?';

  @override
  String roomCallStartChoiceBody(String names) {
    return 'Versión antigua de Secretly; no podrán unirse: $names.';
  }

  @override
  String get roomCallStartChoiceNotify => 'Avisar en el chat que actualicen';

  @override
  String get roomCallStartEncrypted => 'Iniciar cifrada';

  @override
  String get roomCallStartOpen => 'Iniciar sin cifrado';

  @override
  String get roomCallUpdateNotice => 'Hay una llamada cifrada en curso. Actualiza Secretly para unirte.';

  @override
  String get roomCallE2eeScreenShareIos => 'Compartir pantalla desde iPhone aún no está disponible en llamadas cifradas';

  @override
  String get roomCallFull => 'La llamada cifrada está completa';

  @override
  String get roomPrivateTopicNew => 'Nuevo tema';

  @override
  String get roomPrivateTopicOpen => 'Abierto';

  @override
  String get roomPrivateTopicOpenHint => 'Lo ven todos en la sala';

  @override
  String get roomPrivateTopicClosed => 'Privado';

  @override
  String get roomPrivateTopicClosedHint => 'Solo invitados. Los demás no sabrán que existe';

  @override
  String get roomPrivateTopicTitleHint => 'Nombre del tema';

  @override
  String get roomPrivateTopicMembers => 'A quién invitar';

  @override
  String get roomPrivateTopicOnlyYou => 'Solo tú por ahora — puedes añadir personas después';

  @override
  String get roomPrivateTopicCreate => 'Crear';

  @override
  String get roomPrivateTopicFailed => 'No se pudo crear el tema privado';

  @override
  String roomPrivateTopicLimit(int count) {
    return 'Límite de temas privados alcanzado: $count';
  }

  @override
  String get roomPrivateTopicLabel => 'Tema privado';

  @override
  String roomPrivateTopicInRoom(String room) {
    return 'Tema privado · $room';
  }

  @override
  String get roomPrivateTopicAllowMembers => 'Crear temas privados';

  @override
  String get spaceGateEnterCode => 'Introduce tu código';

  @override
  String get spaceGateWrongCode => 'El código no coincide. Inténtalo de nuevo.';

  @override
  String spaceGateWaitSeconds(int seconds) {
    return 'Espera $seconds s';
  }

  @override
  String get spaceGateUnlock => 'Desbloquear';

  @override
  String get spaceGateUseBiometrics => 'Usar biometría';

  @override
  String get spaceGateBiometricReason => 'Desbloquea Secretly';

  @override
  String get duressSetupTitle => 'Código de coacción';

  @override
  String get duressSetupDescription => 'Este código abre un perfil aparte y vacío en lugar del suyo. Debe ser distinto de su código real. Quien le vea introducirlo verá un mensajero recién instalado.';

  @override
  String get duressSectionTitle => 'Código de coacción';

  @override
  String get duressSectionSubtitleSet => 'Configurado. Un segundo código abre un perfil independiente y vacío.';

  @override
  String get duressSectionSubtitleUnset => 'Un segundo código que abre un perfil independiente y vacío en lugar del tuyo.';

  @override
  String get duressSectionChange => 'Cambiar';

  @override
  String get duressSectionSetUp => 'Configurar';

  @override
  String get duressWipeMainTitle => 'Borrar el perfil principal al introducir el código';

  @override
  String get duressWipeMainSubtitle => 'Irreversible. La recuperación solo es posible desde un Recovery Kit o una copia de seguridad.';

  @override
  String get duressRemoveCode => 'Quitar el código de coacción';

  @override
  String duressWipeAfterAttemptsTitle(int attempts) {
    return 'Borrar todo después de $attempts intentos fallidos';
  }

  @override
  String get duressWipeAfterAttemptsSubtitle => 'Ambos perfiles y el propio bloqueo. Tras 3 intentos fallidos ya se aplica un retardo.';

  @override
  String get duressSectionFootnote => 'Protege ante un control del tipo «muéstrame tu teléfono», pero no ante un análisis forense del dispositivo. La biometría siempre abre el perfil principal. Para volver a él desde el perfil señuelo, cierra la app e introduce tu código real.';

  @override
  String get duressSaveFailed => 'No se pudo guardar.';

  @override
  String get netSettingsImportNoNewMessages => 'No hay mensajes nuevos para este dispositivo.';

  @override
  String netSettingsImportReceived(int count) {
    return 'Mensajes recibidos: $count';
  }

  @override
  String get netSettingsImportNotEnvelopeFile => 'Este no es un archivo de mensajes de Secretly o ha sido modificado.';

  @override
  String get netSettingsImportCouldNotOpen => 'No se pudo abrir el archivo.';

  @override
  String get netSettingsImportCouldNotRead => 'No se pudo leer el archivo. Ábrelo en Secretly: Ajustes → Sin internet → «Abrir un archivo de mensajes».';

  @override
  String get netSettingsPathDirect => 'Directo';

  @override
  String get netSettingsPathFallback => 'Por dirección alternativa';

  @override
  String get netSettingsPathMirror => 'A través de un espejo';

  @override
  String get netSettingsPathCdn => 'A través de CDN';

  @override
  String get netSettingsPathProxy => 'A través de proxy';

  @override
  String get netSettingsPathSocks => 'A través de SOCKS';

  @override
  String get netSettingsPathTor => 'A través de Tor';

  @override
  String get netSettingsProxyHostError => 'Introduce un nombre de servidor, por ejemplo proxy.example.org';

  @override
  String get netSettingsSocksAddressError => 'Introduce una dirección como 127.0.0.1:9050';

  @override
  String get netSettingsNoContactsYet => 'Aún no hay contactos.';

  @override
  String get netSettingsPickRecipientTitle => 'Para quién es el archivo';

  @override
  String get netSettingsNothingToCarry => 'No hay nada que llevar a este contacto de la última semana.';

  @override
  String get netSettingsCouldNotCreateFile => 'No se pudo crear el archivo.';

  @override
  String get netSettingsTitle => 'Red';

  @override
  String get netSettingsPathToServersTitle => 'Ruta a los servidores';

  @override
  String get netSettingsPathDirectOff => 'Directo. Las rutas alternativas están desactivadas o no están disponibles.';

  @override
  String get netSettingsTryAlternativeTitle => 'Buscar rutas alternativas';

  @override
  String get netSettingsTryAlternativeSubtitle => 'Cuando la ruta directa está bloqueada, la app prueba por su cuenta direcciones alternativas, espejos y proxies. El contenido sigue cifrado de extremo a extremo.';

  @override
  String get netSettingsVolunteerProxyTitle => 'Proxy voluntario';

  @override
  String get netSettingsVolunteerProxyDescription => 'Un enlace como secretly://proxy#host. El propietario del proxy no puede leer tu tráfico, pero sí ve que usas Secretly.';

  @override
  String get netSettingsSocksTitle => 'SOCKS5 (por ejemplo, Tor a través de Orbot)';

  @override
  String get netSettingsSendWithoutNetworkTitle => 'Enviar sin red';

  @override
  String get netSettingsSendWithoutNetworkSubtitle => 'Un archivo con tus mensajes cifrados a un contacto de la última semana. Entrégalo como quieras: memoria USB, Bluetooth u otro mensajero.';

  @override
  String get netSettingsOpenMessageFileTitle => 'Abrir un archivo de mensajes';

  @override
  String get netSettingsOpenMessageFileSubtitle => 'Un archivo .secretly de un contacto. Se omiten los mensajes para otros dispositivos y los que ya tienes.';

  @override
  String get netSettingsDeliveryReportsTitle => 'Informes de entrega anónimos';

  @override
  String get netSettingsDeliveryReportsSubtitle => 'Una vez al día: plataforma, tipo de red, qué ruta funcionó y cuáles fallaron, país según el idioma del sistema. Sin identificadores ni direcciones.';

  @override
  String get netSettingsOrbotTitle => 'A través de Orbot (Tor)';

  @override
  String get netSettingsOrbotSubtitle => 'Rellena la dirección SOCKS de Orbot: 127.0.0.1:9050. Instala Orbot e inícialo; Secretly no puede comprobar si está funcionando.';

  @override
  String get netSettingsOrbotDone => 'Dirección SOCKS establecida en Orbot. Inicia Orbot y vuelve aquí.';

  @override
  String get netSettingsTorTitle => 'Tor como último recurso';

  @override
  String get netSettingsTorSubtitle => 'Más lento y consume más batería; solo se usa cuando todo lo demás está bloqueado.';

  @override
  String get socialRecoveryGuardiansTitle => 'Guardianes';

  @override
  String get socialRecoveryEntryGuardiansSubtitle => 'Amigos que juntos pueden recuperar tu perfil si pierdes el teléfono. Por separado, ninguno puede hacer nada.';

  @override
  String get socialRecoveryHelpSomeoneTitle => 'Ayudar a alguien a recuperar';

  @override
  String get socialRecoveryHelpSomeoneSubtitle => 'Si eres el guardián de alguien.';

  @override
  String get socialRecoveryRecoverMineTitle => 'Recuperar mi perfil';

  @override
  String get socialRecoveryRecoverMineSubtitle => 'En un teléfono nuevo, con la ayuda de tus guardianes.';

  @override
  String get socialRecoveryNeedTwoGuardians => 'Elige al menos dos guardianes.';

  @override
  String get socialRecoverySendSharesFailed => 'No se pudieron enviar las partes. Comprueba tu conexión.';

  @override
  String get socialRecoveryOwnerIntro => 'Tu perfil se divide en partes entre los guardianes. Para recuperarlo necesitas tantos de ellos como elijas. Elige personas cuya voz reconozcas y con las que hayas comprobado el código de seguridad.';

  @override
  String get socialRecoveryIsSetUp => 'La recuperación está configurada';

  @override
  String get socialRecoveryWaitingConfirmations => 'Esperando confirmaciones';

  @override
  String socialRecoveryConfirmedProgress(int accepted, int total, int threshold) {
    return '$accepted de $total confirmados. Se necesitan $threshold para recuperar.';
  }

  @override
  String get socialRecoveryGuardianHoldsPart => 'Guarda una parte';

  @override
  String get socialRecoveryGuardianNotSent => 'No enviado';

  @override
  String get socialRecoveryGuardianSentWaiting => 'Enviado, esperando';

  @override
  String socialRecoveryPickContacts(int max) {
    return 'Elige de 2 a $max contactos';
  }

  @override
  String get socialRecoveryNoContactsYet => 'Aún no hay contactos.';

  @override
  String socialRecoveryThresholdLabel(int threshold, int total) {
    return 'Guardianes necesarios para recuperar: $threshold de $total';
  }

  @override
  String get socialRecoveryThresholdWarning => 'Esa cantidad de guardianes, actuando juntos, podría recuperar tu perfil sin ti. Evita personas que se conozcan demasiado entre sí.';

  @override
  String get socialRecoverySendParts => 'Enviar las partes';

  @override
  String get socialRecoveryUpdateGuardians => 'Actualizar guardianes';

  @override
  String get socialRecoveryTurnOff => 'Desactivar la recuperación';

  @override
  String get socialRecoveryCodeScanTitle => 'Código de recuperación';

  @override
  String get socialRecoveryNotRecoveryCode => 'Este no es un código de recuperación.';

  @override
  String get socialRecoveryNoCodeInClipboard => 'No hay ningún código de recuperación en el portapapeles.';

  @override
  String get socialRecoverySendFailed => 'No se pudo enviar. Comprueba tu conexión.';

  @override
  String get socialRecoveryHelpRecoverTitle => 'Ayudar a recuperar';

  @override
  String get socialRecoveryNotGuardianYet => 'Todavía no eres el guardián de nadie. Cuando alguien te elija, su nombre aparecerá aquí.';

  @override
  String get socialRecoveryWhoAreYouHelping => 'A quién estás ayudando';

  @override
  String socialRecoveryThresholdOfGuardians(int threshold, int guardians) {
    return 'Se necesitan $threshold de $guardians guardianes';
  }

  @override
  String get socialRecoveryScanCode => 'Escanear código';

  @override
  String get socialRecoveryPasteCode => 'Pegar código';

  @override
  String get socialRecoveryCheckWordsByVoice => 'Comprueba las palabras por voz';

  @override
  String get socialRecoveryCheckWordsExplanation => 'Llama a la persona o quedad en persona. Pídele que lea las palabras de su pantalla. Si alguna palabra no coincide, o no estás seguro de que sea ella, no envíes nada. Así es como un atacante se apoderaría del perfil de otra persona.';

  @override
  String get socialRecoveryHeardWordsConfirm => 'He escuchado estas palabras de esta persona';

  @override
  String get socialRecoverySent => 'Enviado';

  @override
  String get socialRecoverySendMyPart => 'Enviar mi parte';

  @override
  String get socialRecoveryRecoverProfileTitle => 'Recuperar perfil';

  @override
  String get socialRecoveryRecoverIntro => 'Este teléfono sustituirá el perfil que ahora está abierto por tu perfil anterior. Tus guardianes envían sus partes y, cuando haya suficientes, la app se reinicia con tu perfil.';

  @override
  String get socialRecoveryShowCodeToGuardians => 'Mostrar el código a los guardianes';

  @override
  String get socialRecoveryShowCodeHint => 'Muestra el código a un guardián o envíalo como texto, y luego léele estas palabras en voz alta.';

  @override
  String get socialRecoveryCopyCode => 'Copiar código';

  @override
  String get socialRecoveryWaitingGuardians => 'Esperando a los guardianes';

  @override
  String socialRecoveryReceivedProgress(int received, int threshold) {
    return 'Recibidas $received de $threshold';
  }

  @override
  String get socialRecoveryPartDidNotFit => 'Una de las partes no encajó. Pídeselo a otro guardián.';

  @override
  String socialRecoveryAssembleFailed(String error) {
    return 'No se pudo reconstruir el perfil ($error).';
  }

  @override
  String get socialRecoveryCancel => 'Cancelar';

  @override
  String get disappearingTitle => 'Mensajes temporales';

  @override
  String disappearingSubtitleOn(Object duration) {
    return '$duration · para todos en el chat';
  }

  @override
  String get disappearingDialogHint => 'Los mensajes se eliminan de los dispositivos de todos los participantes cuando se acaba el tiempo. No protege contra capturas de pantalla ni contra dispositivos con una versión antigua de la app.';

  @override
  String get disappearingCustom => 'Personalizado…';

  @override
  String get disappearingCustomTitle => 'Tiempo personalizado';

  @override
  String disappearingCustomHint(Object min, Object max) {
    return 'De $min a $max';
  }

  @override
  String get disappearingUnitSeconds => 'segundos';

  @override
  String get disappearingUnitMinutes => 'minutos';

  @override
  String get disappearingUnitHours => 'horas';

  @override
  String get disappearingUnitDays => 'días';

  @override
  String get disappearingCustomInvalid => 'Introduce un número dentro del rango permitido';

  @override
  String disappearingBannerOn(Object duration) {
    return 'Mensajes temporales: $duration';
  }

  @override
  String get disappearingPeerOutdated => 'Tu contacto tiene una versión antigua de la app: en su lado los mensajes no desaparecerán.';

  @override
  String get disappearingOwnOutdated => 'Uno de tus dispositivos tiene una versión antigua de la app: allí los mensajes no desaparecerán.';

  @override
  String get disappearingSupportUnknown => 'No se pudo comprobar la versión de la app de tu contacto.';

  @override
  String get disappearingChipTooltip => 'Mensajes temporales — para todos en el chat';

  @override
  String get disappearingUpdated => 'Se cambió el temporizador de mensajes temporales';

  @override
  String get disappearingSetFailed => 'No se pudo cambiar el temporizador';

  @override
  String get disappearingAdminOnly => 'Solo el propietario y los administradores pueden cambiar el temporizador';

  @override
  String get disappearingRoomOutdated => 'Algunos miembros tienen una versión antigua de la app: para ellos los mensajes no desaparecerán.';

  @override
  String get disappearingQuoteGone => 'El mensaje desapareció';

  @override
  String get serverAuthAlertTitle => 'La respuesta del servidor no superó la verificación';

  @override
  String get serverAuthAlertBody => 'Alguien entre tú y el servidor de Secretly podría estar alterando los datos. Tus chats existentes siguen protegidos y funcionando. No se aceptarán contactos ni dispositivos nuevos hasta que esto se resuelva. Prueba otra red o un proxy.';

  @override
  String get serverAuthAlertDismiss => 'Entendido';

  @override
  String get stickerPackAccessTitle => 'Quién puede añadir este paquete';

  @override
  String get stickerPackAccessOpen => 'Abierto';

  @override
  String get stickerPackAccessOpenHint => 'Quien reciba un sticker tuyo podrá añadir el paquete completo. Nunca se sube al servidor.';

  @override
  String get stickerPackAccessClosed => 'Cerrado';

  @override
  String get stickerPackAccessClosedHint => 'Solo tú tendrás el paquete. Verán los stickers que les envíes, pero no podrán añadir el paquete. Los stickers enviados se quedan en su dispositivo: esto no impide capturas de pantalla.';

  @override
  String get stickerPackClosedExistingNote => 'Quien ya añadió el paquete lo conservará.';

  @override
  String get stickerPackClosedLabel => 'Paquete cerrado';

  @override
  String get stickerPackClosedNote => 'El autor no permite añadir este paquete';

  @override
  String get stickerCreateFromPhoto => 'Desde una foto';

  @override
  String get stickerCreateTextOnly => 'Sticker de texto';

  @override
  String stickerCreateFailed(String error) {
    return 'No se pudo crear el sticker: $error';
  }

  @override
  String stickerPackMissingNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count stickers por transferir: puede que el autor tenga una versión antigua de la app',
      one: 'Falta $count sticker por transferir: puede que el autor tenga una versión antigua de la app',
    );
    return '$_temp0';
  }

  @override
  String get stickerAddedToPack => 'Sticker añadido al paquete';

  @override
  String stickerSaveFailed(String error) {
    return 'No se pudo guardar: $error';
  }

  @override
  String get stickerFavoritesPackTitle => 'Favoritos';

  @override
  String get stickerAddedToFavorites => 'Sticker añadido a favoritos';

  @override
  String get stickerAnimationUnavailable => 'La animación no está disponible en este dispositivo';

  @override
  String get stickerMotionPickTitle => 'Elige un efecto de movimiento';

  @override
  String get stickerMotionSlow => 'Lento';

  @override
  String get stickerMotionNormal => 'Normal';

  @override
  String get stickerMotionFast => 'Rápido';

  @override
  String get stickerMotionPulse => 'Pulso';

  @override
  String get stickerMotionBounce => 'Salto';

  @override
  String get stickerMotionWobble => 'Balanceo';

  @override
  String get stickerMotionTada => 'Tachán';

  @override
  String get stickerReadyTitle => 'Tu sticker';

  @override
  String get stickerPickEmojiHint => 'Elige los emoji que corresponden al sticker';

  @override
  String get stickerSend => 'Enviar sticker';

  @override
  String get stickerAnimating => 'Animando…';

  @override
  String get stickerChangeMotion => 'Cambiar movimiento';

  @override
  String get stickerAnimatePremium => 'Animar · Premium';

  @override
  String get stickerMakeFavorite => 'Añadir a favoritos';

  @override
  String get stickerAddToPack => 'Añadir al paquete';

  @override
  String get stickerBack => 'Atrás';

  @override
  String get stickerNewPack => 'Nuevo paquete';

  @override
  String get stickerNewPackHint => 'Ponle un nombre al paquete.';

  @override
  String get stickerCreate => 'Crear';

  @override
  String get stickerEditorObjectNotFound => 'No se reconoció ningún objeto';

  @override
  String get stickerEditorPickObject => 'Selecciona un objeto';

  @override
  String get stickerEditorText => 'Texto';

  @override
  String get stickerEditorSelectObject => 'Selecciona el objeto';

  @override
  String get stickerWord => 'Sticker';

  @override
  String get stickerEditorUndo => 'Deshacer';

  @override
  String get stickerEditorRedo => 'Rehacer';

  @override
  String get stickerEditorDelete => 'Eliminar';

  @override
  String get stickerEditorDone => 'Listo';

  @override
  String get stickerEditorBgNone => 'Sin fondo';

  @override
  String get stickerEditorBgSolid => 'Relleno';

  @override
  String get stickerEditorBgPill => 'Etiqueta';

  @override
  String get stickerEditorOutline => 'Contorno';

  @override
  String get stickerEditorBackground => 'Fondo';

  @override
  String get stickerEditorRecut => 'Recortar de nuevo';

  @override
  String get stickerEditorCut => 'Recortar objeto';

  @override
  String get stickerEditorDraw => 'Dibujo';

  @override
  String get stickerEditorAdjust => 'Ajustes';

  @override
  String get stickerEditorEmoji => 'Emoji';

  @override
  String get stickerEditorExposure => 'Exposición';

  @override
  String get stickerEditorContrast => 'Contraste';

  @override
  String get stickerEditorSaturation => 'Saturación';

  @override
  String get stickerEditorTapObjects => 'Toca los objetos que quieres conservar';

  @override
  String get stickerEditorObjectSelected => 'Objeto seleccionado';

  @override
  String stickerPackInstallFailed(String error) {
    return 'No se pudo instalar el paquete de stickers: $error';
  }

  @override
  String stickerPackRemoveFailed(String error) {
    return 'No se pudo eliminar el paquete de stickers: $error';
  }

  @override
  String get stickerPackRemoveTitle => '¿Eliminar el paquete de stickers?';

  @override
  String stickerPackRemoveBody(String title) {
    return 'El paquete \"$title\" seguirá en el catálogo, pero se eliminarán sus archivos locales.';
  }

  @override
  String get stickerPackRemoveAction => 'Eliminar';

  @override
  String stickerPackRemovedSnack(String title) {
    return '\"$title\" eliminado de este dispositivo.';
  }

  @override
  String get stickerPackEdit => 'editar';

  @override
  String get stickerPackCoverUpdated => 'Portada del paquete actualizada';

  @override
  String stickerPackFull(int max) {
    return 'Este paquete ya tiene $max stickers: crea uno nuevo';
  }

  @override
  String get settingsGroupProfile => 'Perfil';

  @override
  String get settingsGroupRecovery => 'Recuperación';

  @override
  String get settingsCaptionAccountRestore => 'El ID y la copia de seguridad sirven para recuperar tu cuenta en un teléfono nuevo. Apunta el ID y guárdalo lejos del teléfono.';

  @override
  String get settingsGroupLeave => 'Cerrar sesión y eliminar';

  @override
  String get settingsCaptionLeave => 'Cerrar sesión borra los datos solo en este dispositivo. Eliminar borra también el perfil del servidor y no se puede deshacer.';

  @override
  String get settingsGroupGeneral => 'General';

  @override
  String get settingsGroupMessages => 'Mensajes';

  @override
  String get settingsCaptionMessages => 'Cualquiera que tenga tu teléfono en la mano puede ver el texto y el nombre en la notificación.';

  @override
  String get settingsGroupCalls => 'Llamadas';

  @override
  String get settingsGroupInApp => 'Dentro de la app';

  @override
  String get settingsCaptionInApp => 'Sonidos y vibración mientras Secretly está abierto.';

  @override
  String get settingsGroupNotificationLook => 'Cómo se ven las notificaciones';

  @override
  String get settingsGroupBackground => 'En segundo plano';

  @override
  String get settingsGroupQr => 'Código QR';

  @override
  String get settingsGroupPersonal => 'Personal';

  @override
  String get settingsGroupWhoCan => 'Quién puede verte y escribirte';

  @override
  String get settingsGroupNewChats => 'Chats nuevos';

  @override
  String get settingsGroupSearchBlocking => 'Búsqueda y bloqueos';

  @override
  String get settingsGroupPhoneContacts => 'Contactos del teléfono';

  @override
  String get settingsGroupInactive => 'Si no entro durante mucho tiempo';

  @override
  String get settingsCaptionInactive => 'Si no abres Secretly durante ese tiempo, la cuenta se elimina sola.';

  @override
  String get settingsGroupAppLanguage => 'Idioma de la app';

  @override
  String get settingsGroupTranslation => 'Traducción';

  @override
  String get settingsGroupStatus => 'Estado';

  @override
  String get settingsGroupBlocked => 'Si Secretly está bloqueado';

  @override
  String get settingsCaptionBlocked => 'Normalmente no hay que configurar nada. El proxy y Orbot son para cuando las rutas alternativas no funcionan.';

  @override
  String get settingsGroupOwnProxy => 'Proxy propio';

  @override
  String get settingsGroupOffline => 'Sin internet';

  @override
  String get settingsCaptionOffline => 'Es un archivo, no una conexión en vivo: tu contacto leerá los mensajes cuando abra el archivo.';

  @override
  String get settingsGroupHelpDelivery => 'Ayudar a mejorar la entrega';

  @override
  String get netHowItWorksTitle => 'Cómo funciona';

  @override
  String get netHowItWorksSubtitle => 'En pocas palabras: cómo evitar bloqueos y enviar sin internet';

  @override
  String get netHowStep1Title => 'Cómo llega un mensaje';

  @override
  String get netHowStep1Body => 'Tu teléfono cifra el mensaje antes de enviarlo. El servidor lo guarda cifrado mientras tu contacto está desconectado y se lo entrega cuando se conecta. El servidor no puede leerlo.';

  @override
  String get netHowStep2Title => 'Si Secretly está bloqueado';

  @override
  String get netHowStep2Body => '«Buscar rutas alternativas» viene activado. La app prueba sola una dirección de reserva, una copia del servidor («espejo») y grandes redes de entrega («CDN»), difíciles de bloquear del todo. La primera conexión puede tardar más.';

  @override
  String get netHowStep3Title => 'Si eso no ayudó';

  @override
  String get netHowStep3Body => 'Pide a alguien de confianza un enlace de proxy y pégalo en «Proxy voluntario». También puedes instalar Orbot, la app de la red Tor. Es más lento y Orbot gasta batería.';

  @override
  String get netHowStep4Title => 'Sin internet en absoluto';

  @override
  String get netHowStep4Body => 'Pulsa «Enviar sin red», elige a tu contacto y pásale el archivo como quieras: memoria USB, AirDrop, Bluetooth. Lo abrirá en Secretly. El archivo solo lleva mensajes ya escritos en la última semana. Aún no hay conexión en vivo por Bluetooth ni a través de teléfonos cercanos.';

  @override
  String get netHowStep5Title => 'Llamadas';

  @override
  String get netHowStep5Body => 'En «Privacidad» puedes ocultar tu dirección en las llamadas: la llamada pasa por nuestro servidor y tu contacto no ve tu dirección IP. El retraso puede crecer un poco.';

  @override
  String get netHowStep6Title => 'Para que los mensajes no lleguen tarde';

  @override
  String get netHowStep6Body => 'El sistema del teléfono puede «dormir» Secretly y entonces los mensajes llegan solo al abrir la app. En «Fiabilidad» verás qué impide la entrega.';

  @override
  String get settingsHelpGotIt => 'Entendido';

  @override
  String get settingsHelpTip => 'Consejo';

  @override
  String get settingsHelpButton => 'Explicación';

  @override
  String get settingsHubAccountGroup => 'Cuenta y protección';

  @override
  String get settingsHubTalkGroup => 'Comunicación';

  @override
  String get settingsHubConnectionGroup => 'Conexión';

  @override
  String get settingsHubPhoneGroup => 'Teléfono';

  @override
  String get settingsHubMoreGroup => 'Más';

  @override
  String get settingsHubAccountSub => 'Nombre, Secretly ID, QR, copia de seguridad';

  @override
  String get settingsHubPrivacySub => 'Quién te ve y puede escribirte';

  @override
  String get settingsHubSecuritySub => 'Bloqueo de la app, chats personales';

  @override
  String get settingsHubDevicesSub => 'Dónde está abierta tu cuenta';

  @override
  String get settingsHubNotificationsSub => 'Mensajes, salas, llamadas';

  @override
  String get settingsHubChatsSub => 'Tema, fondos, burbujas, icono';

  @override
  String get settingsHubLanguageSub => 'Idioma de la app y traducción';

  @override
  String get settingsHubNetworkSub => 'Cómo llega Secretly a sus servidores';

  @override
  String get settingsHubOfflineSub => 'Pasar mensajes en un archivo';

  @override
  String get settingsHubReliabilitySub => 'Qué puede retrasar la entrega';

  @override
  String get settingsHubSystemSub => 'Restablecer y mensajes del sistema';

  @override
  String get settingsHubInviteSub => 'Compartir un enlace';

  @override
  String get settingsHubDonateSub => 'Ayudar al proyecto';

  @override
  String get settingsHubSupportSub => 'Escríbenos';

  @override
  String get settingsHubPolicySub => 'Qué se guarda y dónde';

  @override
  String get settingsHubAboutSub => 'Versión y licencias';

  @override
  String get settingsIntroAccount => 'Cómo te ven los demás y cómo no perder el acceso a tus chats.';

  @override
  String get settingsIntroPrivacy => 'Decide quién ve tus datos y quién puede contactarte.';

  @override
  String get settingsIntroSecurity => 'Protección por si tu teléfono acaba en otras manos.';

  @override
  String get settingsIntroNotifications => 'Qué avisarte y cómo. Empieza por el interruptor principal.';

  @override
  String get settingsIntroLanguage => 'El idioma en el que te habla Secretly.';

  @override
  String get settingsIntroNetwork => 'Cómo se conecta Secretly a sus servidores. Normalmente no hace falta cambiar nada.';

  @override
  String get settingsIntroOffline => 'Si no hay nada de internet, puedes pasar los mensajes en un archivo: en una memoria USB, por Bluetooth o con otra app de mensajería.';

  @override
  String get settingsIntroReliability => 'Comprobamos si el sistema impide que mensajes y llamadas lleguen a tiempo.';

  @override
  String get settingsIntroPower => 'Desactiva los efectos si el teléfono se calienta o se descarga rápido.';

  @override
  String get settingsIntroStorage => 'Cuánto espacio ocupa Secretly en tu teléfono.';

  @override
  String get settingsIntroSystem => 'Acciones de servicio. Úsalas solo si algo ha ido mal.';

  @override
  String get settingsGroupShare => 'Compartir';

  @override
  String get settingsGroupMedia => 'Multimedia';

  @override
  String get settingsGroupData => 'Datos';

  @override
  String get settingsGroupLock => 'Bloqueo';

  @override
  String get settingsGroupManual => 'Configuración manual';

  @override
  String get settingsHelpManual => 'Solo hace falta si las rutas alternativas no han funcionado. Elige una opción: un proxy de un voluntario de confianza, SOCKS5 o Tor con Orbot.';

  @override
  String get settingsGroupConnection => 'Conexión';

  @override
  String get settingsGroupSend => 'Enviar';

  @override
  String get settingsGroupReceive => 'Recibir';

  @override
  String get settingsOpenPersonalChats => 'Abrir chats personales';

  @override
  String get settingsOpenPersonalChatsSub => 'Tu colección oculta de chats';

  @override
  String get offlineStep1Title => 'Crea un archivo';

  @override
  String get offlineStep1Body => 'Elige un contacto: el archivo incluirá tus mensajes cifrados para esa persona de la última semana.';

  @override
  String get offlineStep2Title => 'Pásalo como quieras';

  @override
  String get offlineStep2Body => 'Memoria USB, Bluetooth, AirDrop u otra app de mensajería. Solo el destinatario puede leer los mensajes.';

  @override
  String get offlineStep3Title => 'Tu contacto abre el archivo';

  @override
  String get offlineStep3Body => 'En Secretly: «Sin internet» → «Abrir un archivo de mensajes». Los mensajes aparecerán en el chat.';

  @override
  String get translateSameLanguage => 'El mensaje ya está en este idioma';

  @override
  String get translateUndetected => 'No se pudo detectar el idioma. Elige el idioma original en Ajustes → Idioma.';

  @override
  String get translateUnsupported => 'El traductor del teléfono aún no conoce este idioma';

  @override
  String get translateDownloadFailed => 'No se pudo descargar el paquete de idioma. Revisa la conexión y vuelve a tocar.';

  @override
  String get translateFailed => 'No se pudo traducir. Vuelve a tocar.';

  @override
  String get translateNothing => 'Aquí no hay nada que traducir';

  @override
  String get translateDownloading => 'Descargando el paquete de idioma: solo hace falta una vez';

  @override
  String get translateButtonTooltip => 'Traducir';

  @override
  String get attachmentMetadataScrubFailed => 'No se pudieron quitar la ubicación y los datos del teléfono de este archivo, así que no se envió. Prueba con otra foto o envíala como archivo.';

  @override
  String get backupServerWrongPassword => 'Contraseña incorrecta o no hay copia para este ID de perfil. Revisa el ID, el teclado y las mayúsculas.';

  @override
  String backupServerLocked(String time) {
    return 'Demasiadas contraseñas incorrectas desde esta red. Vuelve a intentarlo después de las $time o desde otra red.';
  }

  @override
  String get backupServerSection => 'Copia en el servidor';

  @override
  String get backupServerDelete => 'Eliminar copia del servidor';

  @override
  String get backupServerDeleteFooter => 'La copia cifrada se elimina del servidor. Las copias de este dispositivo y en archivos se conservan.';

  @override
  String get backupServerDeleteConfirmTitle => '¿Eliminar la copia del servidor?';

  @override
  String get backupServerDeleteConfirmBody => 'No podrás restaurar tus chats desde el servidor en un teléfono nuevo. La copia automática al servidor se desactivará. No se puede deshacer.';

  @override
  String get backupServerDeleteConfirm => 'Eliminar';

  @override
  String get backupServerDeleteDone => 'Copia eliminada del servidor';

  @override
  String get backupServerDeleteNone => 'No había copia en el servidor';

  @override
  String get backupServerDeleteFailed => 'No se pudo eliminar la copia. Revisa la conexión e inténtalo de nuevo.';

  @override
  String get backupAutoErrorNoPassword => 'La copia automática no se crea: no hay contraseña de copia. Configúrala: sin contraseña no se puede cifrar la copia.';

  @override
  String get backupAutoErrorWeakPassword => 'La copia automática no se crea: la contraseña ya no cumple los requisitos. Configura una nueva.';

  @override
  String backupKeystoreUnreadable(String slot) {
    return 'No se pudo leer la clave «$slot» del almacenamiento protegido del teléfono, así que no se creó la copia. Tus chats en este teléfono están intactos. Contacta con soporte: se puede arreglar sin perder datos.';
  }

  @override
  String get stickerDeleteTitle => '¿Eliminar el sticker?';

  @override
  String stickerDeleteBody(String title) {
    return 'El sticker se quitará de «$title». Los que ya enviaste en chats se quedan.';
  }

  @override
  String get stickerDeleteLastTitle => '¿Eliminar todo el paquete?';

  @override
  String stickerDeleteLastBody(String title) {
    return 'Es el último sticker de «$title». Al eliminarlo se elimina todo el paquete.';
  }

  @override
  String get stickerDeleteAction => 'Eliminar';

  @override
  String get stickerPackSettings => 'Ajustes del paquete';

  @override
  String get stickerMore => 'Más';

  @override
  String get stickerPackRemoveFromMine => 'Quitar de mis paquetes';

  @override
  String stickerPackRemoveFromMineBody(String title) {
    return '«$title» desaparecerá de tu panel. El autor y los demás lo conservan; puedes volver a añadirlo tocando un sticker suyo en un chat.';
  }

  @override
  String get stickerPackDeleteWhole => 'Eliminar paquete';

  @override
  String get stickerPackDeleteWholeTitle => '¿Eliminar el paquete?';

  @override
  String stickerPackDeleteWholeBody(String title) {
    return 'El paquete «$title» se eliminará de este dispositivo. Los stickers ya enviados se quedan en los chats.';
  }

  @override
  String get stickerMakeCover => 'Usar como portada';

  @override
  String get stickerRemoveFromFavorites => 'Quitar de favoritos';

  @override
  String get stickerRemovedFromFavorites => 'Quitado de favoritos';

  @override
  String stickerAddToThisPack(String title) {
    return 'Añadir a «$title»';
  }

  @override
  String get stickerAddSticker => 'Añadir sticker';

  @override
  String get welcomeTagline => 'Sin número ni correo. Tu cuenta es una clave que solo vive en tus dispositivos.';

  @override
  String get welcomeCreateAccount => 'Crear cuenta';

  @override
  String get welcomeHaveAccount => 'Ya tengo una cuenta';

  @override
  String welcomeTermsNotice(String terms, String privacy) {
    return 'Al continuar, aceptas los $terms y la $privacy';
  }

  @override
  String get welcomeTermsLink => 'términos';

  @override
  String get welcomePrivacyLink => 'política de privacidad';

  @override
  String get welcomeNameTitle => '¿Cómo te llamas?';

  @override
  String get welcomeNameBody => 'Este nombre lo verán tus contactos. Puedes cambiarlo.';

  @override
  String get welcomeNameHint => 'Nombre o apodo';

  @override
  String get welcomeKeysStepIdentity => 'Creando tu clave de identidad';

  @override
  String get welcomeKeysStepPrekeys => 'Preparando claves para tus primeros mensajes';

  @override
  String get welcomeKeysStepStorage => 'Cifrando el almacenamiento';

  @override
  String get welcomeKeysReady => 'Tus claves están listas';

  @override
  String get welcomeKeysNote => 'Las claves se crean en este dispositivo: el servidor nunca las ve';

  @override
  String get welcomeBackupTitle => 'Copia de seguridad';

  @override
  String get welcomeBackupBodyCloud => 'Tus chats sobreviven a la pérdida del teléfono. La copia se cifra con una contraseña que solo tú conoces.';

  @override
  String get welcomeBackupBodyDevice => 'La copia se guarda en este dispositivo. Pásala a uno nuevo junto con la contraseña.';

  @override
  String get welcomeBackupInCloud => 'En la nube';

  @override
  String get welcomeBackupOnDevice => 'En el dispositivo';

  @override
  String get welcomeBackupPasswordHint => 'Crea una contraseña';

  @override
  String get welcomeBackupPasswordRepeatHint => 'Repite la contraseña';

  @override
  String get welcomePasswordShow => 'Mostrar';

  @override
  String get welcomePasswordHide => 'Ocultar';

  @override
  String get welcomePasswordStrong => 'Segura';

  @override
  String get welcomePasswordVeryStrong => 'Muy segura';

  @override
  String get welcomeBackupEnable => 'Activar copia';

  @override
  String get welcomeBackupLater => 'Configurar más tarde';

  @override
  String get welcomeBackupOnTitle => 'Copia activada';

  @override
  String welcomeBackupOnBody(String schedule) {
    return '$schedule. Puedes cambiarlo en Ajustes.';
  }

  @override
  String get welcomeNotifyTitle => 'No te pierdas mensajes';

  @override
  String get welcomeNotifyBody => 'Apple y Google solo transmiten un aviso de que hay algo nuevo: el texto nunca pasa por ellos.';

  @override
  String get welcomeNotifyPreviewMessage => 'Mensaje nuevo';

  @override
  String get welcomeNotifyPreviewCall => 'Llamada entrante';

  @override
  String get welcomeNotifyNow => 'ahora';

  @override
  String get welcomeNotifyAllow => 'Permitir notificaciones';

  @override
  String get welcomeNotifyNotNow => 'Ahora no';

  @override
  String welcomeDoneTitle(String name) {
    return 'Te damos la bienvenida, $name';
  }

  @override
  String get welcomeDoneTitleNoName => 'Te damos la bienvenida';

  @override
  String get welcomeDoneBody => 'Tu cuenta está lista. Invita a las personas con las que quieres chatear.';

  @override
  String get welcomeDoneIdCaption => 'Tu Secretly ID: con él te encuentran y recuperas tu cuenta. Guárdalo bien.';

  @override
  String get welcomeCopy => 'Copiar';

  @override
  String get welcomeCopied => 'Copiado';

  @override
  String get welcomeOpenApp => 'Abrir Secretly';

  @override
  String get welcomeRestoreTitle => 'Restaurar';

  @override
  String get welcomeRestoreSubtitle => '¿De dónde recuperamos tu cuenta?';

  @override
  String get welcomeRestoreCloudTitle => 'Copia en la nube';

  @override
  String get welcomeRestoreCloudBody => 'Necesitas tu Secretly ID y la contraseña de la copia';

  @override
  String get welcomeRestoreCloudFormBody => 'Introduce tu Secretly ID y la contraseña de la copia.';

  @override
  String get welcomeRestoreBackupPasswordHint => 'Contraseña de la copia';

  @override
  String get welcomeRestoreFileTitle => 'Archivo en el dispositivo';

  @override
  String get welcomeRestoreFileFormTitle => 'Archivo de copia';

  @override
  String get welcomeRestoreFileFormBody => 'Elige la copia e introduce su contraseña.';

  @override
  String get welcomeRestoreFilePick => 'Buscar una copia en el dispositivo';

  @override
  String get welcomeRestoreFileChosen => 'Archivo elegido';

  @override
  String get welcomeRestoreFileOther => 'Cambiar';

  @override
  String get welcomeRestoreStepDownload => 'Descargando la copia';

  @override
  String get welcomeRestoreStepDecrypt => 'Comprobando la contraseña y descifrando';

  @override
  String get welcomeRestoreStepApply => 'Recuperando chats y contactos';

  @override
  String get welcomeRestoreNote => 'La copia se descifra en este dispositivo. El servidor no ve su contenido.';

  @override
  String get welcomeNewLoginTitle => '¿Eres tú quien inicia sesión?';

  @override
  String get welcomeNewLoginBody => 'Un dispositivo nuevo pide acceso a tu cuenta. Permítelo solo si es tuyo.';

  @override
  String get welcomeNewLoginUnknownDevice => 'Dispositivo nuevo';

  @override
  String welcomeNewLoginTime(String time) {
    return 'Hoy a las $time';
  }

  @override
  String get welcomeNewLoginSyncSection => 'Qué pasar al dispositivo nuevo';

  @override
  String get welcomeNewLoginApprove => 'Sí, soy yo';

  @override
  String get welcomeNewLoginDecline => 'No: rechazar el acceso';

  @override
  String get welcomeStart => 'Empezar';

  @override
  String get welcomeDesktopChooseTitle => 'Conecta este ordenador';

  @override
  String get welcomeDesktopChooseBody => 'Lo más rápido es con un teléfono que ya tenga Secretly. Todos tus chats pasarán aquí.';

  @override
  String get welcomeOr => 'o';

  @override
  String get welcomeDesktopNewAccount => 'Cuenta nueva';

  @override
  String get welcomeMoreInfo => 'Más información';

  @override
  String get welcomeDesktopQrTitle => 'Escanea con el teléfono';

  @override
  String welcomeDesktopUsePhonePrompt(String link) {
    return '¿Tienes a mano un teléfono con Secretly? $link: así el teléfono no pierde el acceso.';
  }

  @override
  String get welcomeDesktopUsePhoneLink => 'Inicia sesión con él';

  @override
  String get welcomeDesktopTakeOverUsePhone => 'Conectar con el teléfono';

  @override
  String get welcomeDesktopKitKeepApart => 'Guárdalo fuera de este ordenador: en un USB o en la nube.';

  @override
  String get pickerDone => 'OK';

  @override
  String get chatSwipeMute => 'Silenciar';

  @override
  String get chatSwipeUnmute => 'Con sonido';

  @override
  String get iconStyleClassic => 'Clásico';

  @override
  String get iconStyleGlossy => 'Brillante';

  @override
  String get iconStyleClay => 'Arcilla';

  @override
  String get iconStyleFrost => 'Esmerilado';

  @override
  String get iconStylePastel => 'Pastel';

  @override
  String get iconStyleNeon => 'Neón';

  @override
  String get iconStyleAurora => 'Aurora';

  @override
  String get iconStyleCircles => 'Círculos';

  @override
  String get iconStyleStickers => 'Pegatinas';

  @override
  String get iconStyleMono => 'Monolito';

  @override
  String get iconStyleGlass => 'Liquid Glass';

  @override
  String get settingsRowReliability => 'Fiabilidad';

  @override
  String get settingsRowNeedsAttention => 'Requiere atención';

  @override
  String get settingsRowPower => 'Energía';

  @override
  String get settingsRowPowerSub => 'Menos calor y consumo de batería';

  @override
  String get settingsRowSystemNotice => 'Hay un mensaje del sistema';

  @override
  String get settingsRowInvite => 'Invitar a amigos';

  @override
  String get settingsRowDonate => 'Apoyar a Secretly';

  @override
  String get settingsRowSupport => 'Soporte';

  @override
  String get settingsRowPolicy => 'Política de privacidad';

  @override
  String get settingsRowAbout => 'Acerca de Secretly';

  @override
  String get settingsProfileCardSub => 'Secretly ID, perfil QR';

  @override
  String get settingsProfileQr => 'Código QR del perfil';

  @override
  String settingsSearchNoResults(String query) {
    return 'No hay resultados para «$query»';
  }

  @override
  String get settingsPremiumTeaser => 'Más límites, temas, marcos y mucho más';

  @override
  String get appearanceTitle => 'Apariencia';

  @override
  String get appearanceResetTitle => '¿Restablecer la apariencia?';

  @override
  String get appearanceResetBody => 'El modo, el tema, el fondo, el fondo de chat, las burbujas, el tamaño del texto, los colores y el estilo de iconos vuelven a los valores predeterminados. Los ajustes de protección y el icono de la app no cambian.';

  @override
  String get appearanceTabTheme => 'Tema';

  @override
  String get appearanceTabThemeDesc => 'Modo y colores de la interfaz';

  @override
  String get appearanceTabWallpaper => 'Fondo';

  @override
  String get appearanceTabWallpaperDesc => 'Fondo dentro de las conversaciones';

  @override
  String get appearanceTabBubbles => 'Burbujas';

  @override
  String get appearanceTabIcons => 'Iconos';

  @override
  String get appearanceTabIconsDesc => 'Estilo de los iconos de ajustes';

  @override
  String get appearanceTabAppIcon => 'Icono';

  @override
  String get appearanceTabAppIconDesc => 'Icono en la pantalla de inicio';

  @override
  String get appearanceTabBehavior => 'Comportamiento';

  @override
  String get appearanceTabBehaviorDesc => 'Protección y visibilidad';

  @override
  String get appearanceModeLight => 'Claro';

  @override
  String get appearanceModeDark => 'Oscuro';

  @override
  String get appearanceModeAuto => 'Auto';

  @override
  String get appearanceAllWallpapers => 'Más';

  @override
  String get appearanceNickColors => 'Color de los nombres en las respuestas';

  @override
  String get appearanceIndicatorColors => 'Color de marcas e indicadores';

  @override
  String appearanceTabPosition(int current, int total) {
    return 'Categoría $current de $total';
  }

  @override
  String get appearancePrevTab => 'Categoría anterior';

  @override
  String get appearanceNextTab => 'Categoría siguiente';

  @override
  String get appearanceModified => 'modificado';

  @override
  String get appearanceHideScreen => 'Ocultar el contenido de la pantalla';

  @override
  String get appearanceHideScreenAndroid => 'Las capturas y la grabación de pantalla quedan bloqueadas y la vista previa de la app aparece vacía. Compartir pantalla y algunas herramientas de accesibilidad dejarán de funcionar.';

  @override
  String get appearanceHideScreenIos => 'El contenido se oculta en el selector de apps. iOS no permite a las apps bloquear capturas de pantalla.';

  @override
  String get appearanceHideScreenRefused => 'El sistema rechazó el ajuste: el contenido de la pantalla no está oculto.';

  @override
  String get appearanceAppIconAndroidNote => 'El icono cambia cuando se actualiza la pantalla de inicio; puede tardar unos segundos.';

  @override
  String get desktopAppearanceIconStyle => 'Estilo de iconos';

  @override
  String get desktopAppearanceIconStyleHint => 'Iconos de las secciones de ajustes. Cada dispositivo guarda su propia elección.';

  @override
  String get appearanceTabText => 'Texto';

  @override
  String get appearanceTabTextDesc => 'Tamaño, nombres, marcas';

  @override
  String get appearanceTabBackground => 'Fondo';

  @override
  String get appearanceTabBackgroundDesc => 'Fondos suaves y difuminados para los temas oscuro y claro';

  @override
  String get appearanceTabBubblesShapeDesc => 'Color y forma de los mensajes';

  @override
  String get appearanceTextSize => 'Tamaño del texto';

  @override
  String get appearanceBubbleRadius => 'Redondeo de esquinas';

  @override
  String get appBackdropTheme => 'Según el tema';

  @override
  String get appBackdropDusk => 'Crepúsculo';

  @override
  String get appBackdropOcean => 'Océano';

  @override
  String get appBackdropSunset => 'Atardecer';

  @override
  String get appBackdropMint => 'Menta';

  @override
  String get appBackdropLavender => 'Lavanda';

  @override
  String get appBackdropPeach => 'Melocotón';

  @override
  String get appBackdropAurora => 'Aurora';

  @override
  String get appBackdropBerry => 'Bayas';

  @override
  String get appBackdropAmber => 'Ámbar';

  @override
  String get appBackdropSilver => 'Plateado';

  @override
  String mvCounter(int current, int total) {
    return '$current de $total';
  }

  @override
  String get mvReply => 'Responder';

  @override
  String get mvForward => 'Reenviar';

  @override
  String get mvEdit => 'Editar';

  @override
  String get mvShare => 'Compartir';

  @override
  String get mvDelete => 'Eliminar';

  @override
  String get mvMenu => 'Más';

  @override
  String get mvSaveToGallery => 'Guardar en la galería';

  @override
  String get mvSaveAsFile => 'Guardar como archivo';

  @override
  String get mvShowInChat => 'Mostrar en el chat';

  @override
  String get mvAllMedia => 'Todo el contenido';

  @override
  String mvAllMediaCount(int count) {
    return 'Todo el contenido · $count';
  }

  @override
  String get mvCopy => 'Copiar';

  @override
  String get mvCopied => 'Copiado';

  @override
  String get mvShowFullCaption => 'Mostrar todo';

  @override
  String get mvDeletePhotoTitle => '¿Eliminar la foto?';

  @override
  String get mvDeleteVideoTitle => '¿Eliminar el vídeo?';

  @override
  String get mvDeleteOwnHint => 'Puedes eliminarlo solo para ti o para ambos.';

  @override
  String get mvDeleteOwnGroupHint => 'Puedes eliminarlo solo para ti o para todos.';

  @override
  String get mvDeleteTheirsHint => 'Las fotos y vídeos de otras personas se eliminan solo para ti.';

  @override
  String get mvDeleteLocalHint => 'Se eliminará solo en este dispositivo.';

  @override
  String mvDeleteForBoth(String name) {
    return 'Eliminar para mí y para $name';
  }

  @override
  String get mvDeleteForEveryone => 'Eliminar para todos';

  @override
  String get mvDeleteForMeOnly => 'Eliminar solo para mí';

  @override
  String get mvDeleteForMe => 'Eliminar para mí';

  @override
  String get mvPhotoDeleted => 'Foto eliminada';

  @override
  String get mvVideoDeleted => 'Vídeo eliminado';

  @override
  String get mvSavedToGallery => 'Guardado en la galería';

  @override
  String get mvChangesSaved => 'Cambios guardados';

  @override
  String get mvYou => 'Tú';

  @override
  String get mvPlay => 'Reproducir';

  @override
  String get mvPause => 'Pausa';

  @override
  String get mvReplay => 'Volver a ver';

  @override
  String get mvMute => 'Silenciar';

  @override
  String get mvUnmute => 'Activar sonido';

  @override
  String get mvSpeed => 'Velocidad';

  @override
  String get mvSeekBack => '−5 s';

  @override
  String get mvSeekForward => '+5 s';

  @override
  String get meDone => 'Listo';

  @override
  String get meTabCrop => 'Recortar';

  @override
  String get meTabDraw => 'Dibujo';

  @override
  String get meTabAdjust => 'Ajustes';

  @override
  String get meAspectFree => 'Libre';

  @override
  String get meAspectOriginal => 'Original';

  @override
  String get meReset => 'Restablecer';

  @override
  String get meRotate => 'Girar';

  @override
  String get meFlip => 'Voltear';

  @override
  String get meStraighten => 'Enderezar';

  @override
  String get meToolPen => 'Bolígrafo';

  @override
  String get meToolMarker => 'Marcador';

  @override
  String get meToolNeon => 'Neón';

  @override
  String get meToolEraser => 'Borrador';

  @override
  String get meToolText => 'Texto';

  @override
  String get meBrushSize => 'Grosor';

  @override
  String get meHintDraw => 'Dibuja con el dedo sobre la foto';

  @override
  String get meHintText => 'Toca la foto para añadir texto';

  @override
  String get meHintEraser => 'Desliza sobre una línea para borrarla';

  @override
  String get meTextPlaceholder => 'Escribe un texto';

  @override
  String get meTextBackground => 'Fondo';

  @override
  String get meTextHelp => 'Puedes arrastrar el texto por la foto. Tócalo para editarlo.';

  @override
  String get meBrightness => 'Brillo';

  @override
  String get meContrast => 'Contraste';

  @override
  String get meSaturation => 'Saturación';

  @override
  String get meWarmth => 'Calidez';

  @override
  String get meVignette => 'Viñeta';

  @override
  String get meCompare => 'Comparar';

  @override
  String get meUndo => 'Deshacer';

  @override
  String get meRedo => 'Rehacer';

  @override
  String get meDiscardTitle => '¿Descartar los cambios?';

  @override
  String get meDiscardBody => 'Los cambios de esta foto no se guardarán.';

  @override
  String get meDiscardAction => 'Descartar cambios';

  @override
  String mvDateToday(String time) {
    return 'hoy, $time';
  }

  @override
  String mvDateYesterday(String time) {
    return 'ayer, $time';
  }

  @override
  String get vnZoom => 'Zoom';

  @override
  String vnNoteTitle(String name) {
    return '$name · nota de vídeo';
  }

  @override
  String get vnScrubHint => 'Desliza de lado para rebobinar';

  @override
  String get composerEmoji => 'Emojis, stickers y GIF';

  @override
  String get emojiPanelKeyboard => 'Teclado';

  @override
  String get emojiPanelExpand => 'Ampliar el panel';

  @override
  String get emojiPanelSearchHint => 'Buscar emojis: risa, gato, café';

  @override
  String get emojiPanelResults => 'Resultados';

  @override
  String get emojiPanelNothingFound => 'No hay resultados. Prueba «risa», «gato» o «café».';

  @override
  String get emojiPanelFavoritesEmpty => 'Mantén pulsado un sticker para añadirlo a favoritos';

  @override
  String get emojiPanelPreviewHint => 'Desliza por los stickers y suelta para ver el menú';

  @override
  String get emojiPanelGifTrending => 'Tendencias';

  @override
  String get emojiPanelGifNotFound => 'No se encontraron GIF';

  @override
  String get emojiPanelGifLaugh => 'Risa';

  @override
  String get emojiPanelGifLove => 'Amor';

  @override
  String get emojiPanelGifApproval => 'Aprobación';

  @override
  String get emojiPanelGifHello => 'Hola';

  @override
  String get emojiPanelGifHug => 'Abrazo';

  @override
  String get emojiPanelGifCrying => 'Llanto';

  @override
  String get emojiPanelGifExcited => 'Emoción';

  @override
  String get emojiPanelGifThinking => 'Pensando';

  @override
  String get emojiPanelGifSleepy => 'Sueño';

  @override
  String get emojiPanelGifAngry => 'Enfado';

  @override
  String get emojiPanelGifShocked => 'Sorpresa';

  @override
  String get emojiPanelGifDance => 'Baile';

  @override
  String get emojiPanelGifParty => 'Fiesta';

  @override
  String get emojiPanelGifCats => 'Gatos';

  @override
  String get emojiPanelGifDogs => 'Perros';

  @override
  String get emojiPanelGifFire => 'Fuego';

  @override
  String get emojiPanelGifFood => 'Comida';

  @override
  String get emojiPanelGifSport => 'Deporte';

  @override
  String emojiPanelStickerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stickers',
      one: '$count sticker',
    );
    return '$_temp0';
  }

  @override
  String get chatListTimeNow => 'ahora';

  @override
  String chatListTimeMinutes(int count) {
    return '$count min';
  }

  @override
  String get chatListCallInProgress => 'Llamada en curso';

  @override
  String get chatListCallRinging => 'Llamando…';

  @override
  String get eliteBadgeTeamTitle => 'Equipo de Secretly';

  @override
  String get eliteBadgeTeamBody => 'Esta marca confirma que el usuario forma parte del equipo de desarrollo de Secretly.';

  @override
  String get eliteBadgeStatusLabel => 'Estado';

  @override
  String get eliteBadgeRoleFounder => 'Fundador';

  @override
  String get eliteBadgeRoleTester => 'Probador';

  @override
  String get mvEditedTitle => 'Foto editada';

  @override
  String get mvEditedHint => 'El original no cambiará: se enviará una copia editada.';

  @override
  String get mvEditedSend => 'Enviar copia';

  @override
  String get mvEditedDiscard => 'Descartar cambios';

  @override
  String get mvEditedSent => 'Foto editada enviada';

  @override
  String get chatTranslateMenuItem => 'Traducción';

  @override
  String get chatTranslateSheetTitle => 'Traducción en este chat';

  @override
  String get chatTranslateModeLabel => 'Modo';

  @override
  String get chatTranslateModeInherit => 'Como en Ajustes';

  @override
  String get chatTranslateModeOff => 'Desactivada';

  @override
  String get chatTranslateModeButton => 'Botón «Traducir»';

  @override
  String get chatTranslateModeAuto => 'Traducir automáticamente';

  @override
  String get chatTranslateFrom => 'Traducir desde';

  @override
  String get chatTranslateTo => 'Traducir a';

  @override
  String get chatTranslateAutoDetect => 'Detectar automáticamente';

  @override
  String get chatTranslateAppLanguage => 'Idioma de la aplicación';

  @override
  String get chatTranslateReset => 'Restablecer según Ajustes';

  @override
  String get chatTranslateSameLanguagePair => 'El idioma de origen y el de destino coinciden';

  @override
  String get chatTranslateAllLanguages => 'Todos los idiomas';

  @override
  String get chatTranslatePrivacyNote => 'La traducción se hace en el teléfono: el texto no se envía a ningún sitio. El paquete de idioma se descarga una vez.';

  @override
  String get pinnedMessageUnavailable => 'Mensaje no disponible en este dispositivo';

  @override
  String get reactionAllEmoji => 'Todos los emojis';

  @override
  String get composerRecordVoice => 'Mensaje de voz';

  @override
  String get composerRecordVideo => 'Videomensaje';

  @override
  String get composerRecordHint => 'Mantén pulsado para grabar; toca para cambiar';

  @override
  String get videoNoteHintTooShort => 'Demasiado corto — mantén pulsado más';

  @override
  String get videoNoteHintLimitReached => 'Límite alcanzado: 1 minuto';

  @override
  String get videoNoteHintRetake => 'Mantén pulsado el botón para grabar de nuevo';

  @override
  String get videoNoteHintNoPermission => 'El vídeo necesita cámara y micrófono';

  @override
  String get videoNoteHintCameraFailed => 'Cámara no disponible: inténtalo de nuevo';

  @override
  String get videoNoteRecSlideToCancel => 'Desliza a la izquierda para cancelar';

  @override
  String get videoNoteRecReleaseToDelete => 'Suelta para eliminar';

  @override
  String get videoNoteRecPause => 'Pausa';

  @override
  String get videoNoteRecResume => 'Continuar';

  @override
  String get videoNoteRecStop => 'Detener y ver';

  @override
  String get videoNoteRecDelete => 'Eliminar';

  @override
  String get videoNoteRecRetake => 'Repetir';

  @override
  String get videoNoteRecLooped => 'en bucle';

  @override
  String get videoNoteRecFlip => 'Cambiar cámara';

  @override
  String get videoNoteRecLight => 'Luz';

  @override
  String get videoNoteRecPlay => 'Reproducir';

  @override
  String get videoNoteRecTrimStart => 'Inicio del clip';

  @override
  String get videoNoteRecTrimEnd => 'Final del clip';

  @override
  String get videoNoteRecCameraUnavailable => 'Cámara no disponible';

  @override
  String get voiceHintHoldToRecord => 'Mantén pulsado para grabar un audio';

  @override
  String get voiceHintTooShort => 'Demasiado corto: mantén más tiempo';

  @override
  String get voiceHintNoPermission => 'No hay acceso al micrófono';

  @override
  String get voiceHintFailed => 'No se pudo grabar el audio';

  @override
  String get voiceRecSlideToCancel => 'Desliza para cancelar';

  @override
  String get voiceRecReleaseToDelete => 'Suelta para borrar';

  @override
  String get voiceRecDeleted => 'Grabación eliminada';

  @override
  String get voiceRecStop => 'Detener y escuchar';

  @override
  String get voiceRecPlay => 'Reproducir';

  @override
  String get voiceRecPause => 'Pausa';

  @override
  String get emojiCategorySmileys => 'Emoticonos';

  @override
  String get emojiCategoryPeople => 'Personas';

  @override
  String get emojiCategoryAnimals => 'Animales y naturaleza';

  @override
  String get emojiCategoryFood => 'Comida y bebida';

  @override
  String get emojiCategoryTravel => 'Viajes y lugares';

  @override
  String get emojiCategoryActivities => 'Actividades';

  @override
  String get emojiCategoryObjects => 'Objetos';

  @override
  String get emojiCategorySymbols => 'Símbolos';

  @override
  String get emojiCategoryFlags => 'Banderas';

  @override
  String get voicePlaybackSpeed => 'Velocidad de reproducción';

  @override
  String get mvVideoOpenFailed => 'No se pudo abrir el vídeo';

  @override
  String get mvRetry => 'Reintentar';

  @override
  String get mvVideoBuffering => 'Cargando vídeo…';

  @override
  String get appIconChangeFailed => 'No se pudo cambiar el icono de la app. Inténtalo de nuevo.';

  @override
  String get chatUnreadMessagesDivider => 'Mensajes no leídos';

  @override
  String get premiumHubTitle => 'Premium';

  @override
  String get premiumHubRestore => 'Restaurar';

  @override
  String get premiumHubChipFree => 'Plan gratuito';

  @override
  String get premiumHubChipActive => 'Premium activo';

  @override
  String get premiumHubHeroFree => 'Secretly Premium';

  @override
  String get premiumHubHeroPremium => '¡Enhorabuena!';

  @override
  String get premiumHubSubFree => 'Marcos, fondos animados, transcripción de audios y límites mayores. Esto es lo que desbloquea la suscripción.';

  @override
  String get premiumHubSubPremium => 'Todo lo de abajo ya está desbloqueado. Gracias por apoyar Secretly.';

  @override
  String get premiumHubSeenAs => 'Así te ven en los chats';

  @override
  String get premiumHubPlan => 'Plan';

  @override
  String get premiumHubPlanPremium => 'Premium';

  @override
  String get premiumHubPlanLifetime => 'Premium · De por vida';

  @override
  String get premiumHubPlanTeam => 'Premium · Equipo';

  @override
  String get premiumHubPlanLegacy => 'Premium · Apoyo temprano';

  @override
  String get premiumHubRenews => 'Próxima renovación';

  @override
  String get premiumHubPayment => 'Pago';

  @override
  String get premiumHubOneTime => 'pago único';

  @override
  String get premiumHubManage => 'Gestionar suscripción';

  @override
  String get premiumHubFramesCovers => 'MARCOS Y PORTADAS';

  @override
  String get premiumHubAll => 'Todos';

  @override
  String get premiumHubFramesNote => 'Algunos marcos y portadas son gratis. Premium desbloquea el resto.';

  @override
  String get premiumHubGroupProfile => 'PERFIL';

  @override
  String get premiumHubGroupChats => 'CHATS Y ESTILO';

  @override
  String get premiumHubGroupFeatures => 'FUNCIONES';

  @override
  String get premiumHubStatusName => 'Estado con emoji';

  @override
  String get premiumHubStatusDesc => 'Un emoji junto a tu nombre en chats y perfil';

  @override
  String get premiumHubBadgeName => 'Insignia Premium';

  @override
  String get premiumHubBadgeDesc => 'Una marca Premium junto a tu nombre';

  @override
  String get premiumHubVideoName => 'Avatar en vídeo';

  @override
  String get premiumHubVideoDesc => 'Un vídeo corto en lugar de una foto';

  @override
  String get premiumHubCoverName => 'Portada propia';

  @override
  String get premiumHubCoverDesc => 'Una foto o vídeo en la portada del perfil';

  @override
  String get premiumHubWallpaperName => 'Fondos animados';

  @override
  String get premiumHubWallpaperDesc => 'Fondos animados y temas premium';

  @override
  String get premiumHubStickersName => 'Stickers premium';

  @override
  String get premiumHubStickersDesc => 'Paquetes de stickers premium';

  @override
  String get premiumHubAppIconName => 'Icono de la app';

  @override
  String get premiumHubAppIconDesc => 'Iconos premium en tu pantalla de inicio';

  @override
  String get premiumHubRingtonesName => 'Tonos';

  @override
  String get premiumHubRingtonesDesc => 'Tus propios sonidos de llamada y mensajes';

  @override
  String get premiumHubVoiceName => 'IA: voz a texto';

  @override
  String get premiumHubVoiceDesc => 'Transcripción de audios en tu propio dispositivo';

  @override
  String get premiumHubVoiceSample => 'Llego a las 7';

  @override
  String get premiumHubDevicesName => 'Varios dispositivos';

  @override
  String get premiumHubDevicesDesc => 'Secretly en tu ordenador y otros dispositivos';

  @override
  String premiumHubFilesName(String size) {
    return 'Archivos de hasta $size';
  }

  @override
  String premiumHubFilesDesc(String size) {
    return 'En lugar de $size en el plan gratuito';
  }

  @override
  String premiumHubCallsName(int count) {
    return 'Llamadas de hasta $count personas';
  }

  @override
  String premiumHubCallsDesc(int count) {
    return 'En lugar de $count en el plan gratuito';
  }

  @override
  String get premiumHubGroupsName => 'Más grupos y salas propios';

  @override
  String premiumHubGroupsDesc(int premium, int free) {
    return 'Hasta $premium en lugar de $free, sin límite para unirte';
  }

  @override
  String get premiumHubLimits => 'LÍMITES: FREE Y PREMIUM';

  @override
  String get premiumHubColFree => 'Free';

  @override
  String get premiumHubColPremium => 'Premium';

  @override
  String get premiumHubLimitFiles => 'Archivos';

  @override
  String get premiumHubLimitCalls => 'Personas en llamada';

  @override
  String get premiumHubLimitOwnGroups => 'Grupos y salas propios';

  @override
  String get premiumHubLimitJoinedGroups => 'Grupos en los que estás';

  @override
  String get premiumHubLimitDevices => 'Dispositivos';

  @override
  String get premiumHubLimitCosmetics => 'Marcos y portadas';

  @override
  String get premiumHubUnlimited => 'sin límite';

  @override
  String get premiumHubSeveral => 'varios';

  @override
  String get premiumHubSome => 'algunos';

  @override
  String get premiumHubAllValue => 'todos';

  @override
  String get premiumHubSoon => 'PRÓXIMAMENTE EN PREMIUM';

  @override
  String get premiumHubSoonChip => 'Pronto';

  @override
  String get premiumHubSoonSpaces => 'Spaces: canales y comunidades';

  @override
  String get premiumHubSoonStickers => 'Tus propios paquetes de stickers';

  @override
  String get premiumHubSoonStories => 'Historias que desaparecen';

  @override
  String get premiumHubSoonWatch => 'Ver vídeos juntos en llamadas';

  @override
  String get premiumHubSoonHd => 'Videollamadas HD y supresión de ruido';

  @override
  String get premiumHubGet => 'Obtener Premium';

  @override
  String premiumHubSizeMb(int n) {
    return '$n MB';
  }

  @override
  String premiumHubSizeGb(int n) {
    return '$n GB';
  }

  @override
  String get premiumHubLogoHint => 'Logotipo de Secretly hecho de luciérnagas. Arrastra para inclinarlo.';

  @override
  String get translucentCardsTitle => 'Tarjetas translúcidas';

  @override
  String get translucentCardsSubtitle => 'Las tarjetas de ajustes, perfiles y ventanas dejan ver el fondo. Desactívalo para tarjetas opacas.';

  @override
  String get teamCoversTitle => 'Equipo de Secretly';

  @override
  String get teamCoversSubtitle => 'Portadas privadas. No están en el catálogo: solo el equipo puede elegirlas, y todos las ven en tu perfil.';

  @override
  String get settingsStyleSection => 'Estilo';

  @override
  String get whatsNewTitle => 'Conoce Secretly 1.9';

  @override
  String get whatsNewSubtitle => 'Más rápido, más silencioso y aún más profesional.';

  @override
  String get whatsNewOpen => 'Novedades';

  @override
  String get whatsNewLater => 'Más tarde';

  @override
  String get whatsNewHeader => 'Novedades de la 1.9';

  @override
  String get whatsNewNext => 'Siguiente';

  @override
  String get whatsNewStart => 'Empezar';

  @override
  String get whatsNewClose => 'Cerrar';

  @override
  String get whatsNewCard1Title => 'Directo desde la notificación';

  @override
  String get whatsNewCard1Body => 'Toca una notificación: el chat se abre en el primer mensaje sin leer.';

  @override
  String get whatsNewCard2Title => 'Un nuevo aspecto';

  @override
  String get whatsNewCard2Body => 'Islas, paneles y la barra de carpetas: más tranquilo y limpio.';

  @override
  String get whatsNewCard3Title => 'Tu estilo';

  @override
  String get whatsNewCard3Body => 'Tema, fondo, burbujas e icono: todo en «Estilo».';

  @override
  String get whatsNewCard4Title => 'Un perfil con vida';

  @override
  String get whatsNewCard4Body => 'Portadas y marcos animados, y un solo gesto para entrar en tu perfil.';

  @override
  String get whatsNewCard5Title => 'Mensajes';

  @override
  String get whatsNewCard5Body => 'Nuevo campo de texto, emoji, notas de voz y vídeo, y editor de fotos.';

  @override
  String get whatsNewCard6Title => 'Emociones';

  @override
  String get whatsNewCard6Body => 'Reacciones que vuelan y 63 emoji con efecto a pantalla completa.';

  @override
  String get whatsNewDemoSender => 'Alicia';

  @override
  String get whatsNewDemoMessage => '¿Lo miras esta noche?';

  @override
  String get whatsNewDemoNow => 'ahora';

  @override
  String get whatsNewSettingsRow => 'Novedades de la 1.9';

  @override
  String get penHintSearch => 'Busca por usuario y contactos';

  @override
  String get penHintStyle => 'Tema, fondo, burbujas, icono';

  @override
  String get penHintPanels => 'Transparente u opaco';

  @override
  String get penHintCovers => 'Portadas animadas';

  @override
  String get penHintEmoji => 'Emoji, stickers, GIF';

  @override
  String get penHintReactions => 'Mantén pulsado para reaccionar';

  @override
  String get stickerPremiumPackSafe => 'Caja fuerte secreta';

  @override
  String get stickerPremiumPackPixel => 'Pixel';

  @override
  String get stickerPremiumSubtitle => 'Stickers animados para suscriptores Premium';

  @override
  String get stickerPremiumUnlock => 'Desbloquear con Premium';

  @override
  String get stickerPackKids => 'Peques';

  @override
  String get meToolArrow => 'Flecha';

  @override
  String get desktopMenuCopyImage => 'Copiar imagen';

  @override
  String get desktopMenuCopyFile => 'Copiar archivo';

  @override
  String get desktopImageCopied => 'Imagen copiada';

  @override
  String desktopFilesCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos copiados',
      one: 'Archivo copiado',
    );
    return '$_temp0';
  }

  @override
  String get desktopCopyMediaFailed => 'No se pudo copiar';

  @override
  String get desktopDropFilesTitle => 'Enviar sin compresión';

  @override
  String get desktopDropFilesHint => 'Como archivos, en calidad original';

  @override
  String get desktopDropQuickTitle => 'Enviar rápido';

  @override
  String get desktopDropQuickHint => 'Fotos y vídeos, comprimidos';
}
