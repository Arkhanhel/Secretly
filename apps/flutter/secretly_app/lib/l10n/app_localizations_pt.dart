// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Secretly';

  @override
  String get starting => 'Iniciando…';

  @override
  String get encrypting => 'Criptografando…';

  @override
  String errorPrefix(Object error) {
    return 'Erro: $error';
  }

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get notificationsSection => 'Notificações';

  @override
  String get languageSection => 'Idioma';

  @override
  String get comingSoon => 'Em breve';

  @override
  String get idsTitle => 'IDs';

  @override
  String get profileIdLabel => 'ID do perfil';

  @override
  String get deviceIdLabel => 'ID do dispositivo';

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
  String get openMyId => 'Abrir meu ID';

  @override
  String get close => 'Fechar';

  @override
  String get tabChats => 'Conversas';

  @override
  String get tabGroups => 'Salas';

  @override
  String get tabContacts => 'Contatos';

  @override
  String get tabProfile => 'Perfil';

  @override
  String get accountSection => 'Conta';

  @override
  String get chatsSection => 'Conversas';

  @override
  String get privacySection => 'Privacidade';

  @override
  String get devicesSection => 'Dispositivos';

  @override
  String get systemSection => 'Sistema';

  @override
  String get languageSystemDefault => 'Padrão do sistema';

  @override
  String languageSystemCurrent(Object language) {
    return 'Sistema ($language)';
  }

  @override
  String get languageChooseAppLanguage => 'Escolher idioma do app';

  @override
  String get languageAvailableWave1 => 'Disponível: inglês, russo, ucraniano, espanhol, português (Brasil), francês e alemão. Você também pode seguir o idioma do sistema.';

  @override
  String get languageMessageTranslation => 'Tradução de mensagens';

  @override
  String get languageShowTranslateButton => 'Mostrar botão Traduzir';

  @override
  String get languageTranslateWholeChats => 'Traduzir conversas inteiras';

  @override
  String get favoritesTitle => 'Favoritos';

  @override
  String get favoritesSubtitle => 'Suas notas pessoais';

  @override
  String get favoritesEmptyTitle => 'Ainda não há favoritos';

  @override
  String get favoritesEmptySubtitle => 'Envie mensagens, arquivos e notas para cá para mantê-los privados nos seus dispositivos.';

  @override
  String get favoritesPersonalNotebookLabel => 'Notas pessoais';

  @override
  String get more => 'Mais';

  @override
  String get stickersRecent => 'Stickers recentes';

  @override
  String get searchStickers => 'Buscar stickers';

  @override
  String get noStickersFound => 'Nenhum sticker encontrado';

  @override
  String get noRecentStickers => 'Seus stickers recentes aparecerão aqui';

  @override
  String get cancelSelection => 'Cancelar seleção';

  @override
  String get chatsTitle => 'Conversas';

  @override
  String get newChat => 'Nova conversa';

  @override
  String get openContactsToStartChat => 'Abra Contatos para iniciar uma conversa';

  @override
  String get noChatsYet => 'Ainda não há conversas';

  @override
  String get openDemoChat => 'Abrir conversa de demonstração';

  @override
  String get archive => 'Arquivar';

  @override
  String get unarchive => 'Desarquivar';

  @override
  String get pin => 'Fixar';

  @override
  String get unpin => 'Desafixar';

  @override
  String get clearHistory => 'Limpar histórico';

  @override
  String archiveHeader(Object count) {
    return 'Arquivo ($count)';
  }

  @override
  String deleteChatsConfirmTitle(Object count) {
    return 'Excluir $count conversa(s)?';
  }

  @override
  String get deleteChatsConfirmBody => 'Isso remove as conversas apenas deste dispositivo.';

  @override
  String clearHistoryConfirmTitle(Object count) {
    return 'Limpar histórico de $count conversa(s)?';
  }

  @override
  String get clearHistoryConfirmBody => 'Isso remove as mensagens apenas deste dispositivo.';

  @override
  String get contactsTitle => 'Contatos';

  @override
  String get contactsTab => 'Contatos';

  @override
  String get requestsTab => 'Solicitações';

  @override
  String get addContact => 'Adicionar contato';

  @override
  String get deleteContact => 'Excluir contato';

  @override
  String get noContactsYet => 'Ainda não há contatos';

  @override
  String get noRequests => 'Nenhuma solicitação';

  @override
  String get secretlyIdLabel => 'Secretly ID';

  @override
  String get secretlyIdHint => 'XXXX-XXXX-...-CHECK';

  @override
  String get nameOptionalLabel => 'Nome (opcional)';

  @override
  String get scanContactQrTitle => 'Escanear QR do contato';

  @override
  String get qrMissingSecretlyId => 'O QR não contém um Secretly ID';

  @override
  String get differentServerTitle => 'Servidor diferente';

  @override
  String differentServerBody(Object qrServer, Object appServer) {
    return 'Este QR pertence a outro servidor.\n\nServidor do QR: $qrServer\nEste app: $appServer\n\nInstale o mesmo APK/servidor nos dois telefones.';
  }

  @override
  String get contactActionProfileNotFound => 'O Secretly ID não foi encontrado neste servidor.';

  @override
  String get contactActionTransportBlocked => 'Esta ação está indisponível porque o app está vinculado a outro servidor.';

  @override
  String get contactActionServiceUnavailable => 'O servidor está indisponível agora. Tente novamente em instantes.';

  @override
  String get contactActionCallsDisabled => 'As chamadas estão desativadas nas configurações de privacidade.';

  @override
  String get contactActionCallsDisabledForContact => 'As chamadas estão desativadas para este contato.';

  @override
  String get callServiceUnavailable => 'O serviço de chamadas está indisponível agora.';

  @override
  String get callAlreadyInProgress => 'Outra chamada já está em andamento.';

  @override
  String get callIceUnavailable => 'A configuração segura da chamada está indisponível agora. Tente novamente em instantes.';

  @override
  String get callPermissionDenied => 'O acesso ao microfone ou à câmera está bloqueado. Permita o acesso e tente novamente.';

  @override
  String get callNegotiationFailed => 'Não foi possível estabelecer a chamada segura. Tente novamente.';

  @override
  String get callConnectionInterrupted => 'A conexão da chamada foi interrompida. Tente novamente.';

  @override
  String get callActionGeneric => 'Não foi possível iniciar a chamada. Tente novamente.';

  @override
  String get callEncryptedBadge => 'Criptografia de ponta a ponta';

  @override
  String get incomingVideoCall => 'Chamada de vídeo recebida';

  @override
  String get incomingVoiceCall => 'Chamada de voz recebida';

  @override
  String get callDecline => 'Recusar';

  @override
  String get callConnectionUnstable => 'Conexão instável';

  @override
  String get callNetworkVeryWeak => 'Sinal de rede muito fraco';

  @override
  String get callNetworkWeak => 'Sinal de rede fraco';

  @override
  String get callEnded => 'Chamada encerrada';

  @override
  String get callReplacedByNewerAttempt => 'A chamada foi substituída por uma tentativa mais recente';

  @override
  String get callDeclined => 'Chamada recusada';

  @override
  String get callYouDeclined => 'Você recusou';

  @override
  String get callNoAnswer => 'Sem resposta';

  @override
  String get callConnectionError => 'Erro de conexão';

  @override
  String get callVideoUnavailable => 'Vídeo indisponível';

  @override
  String get callWaitingForRemoteVideo => 'Aguardando vídeo remoto...';

  @override
  String get callAttachingRemoteVideo => 'Anexando vídeo remoto...';

  @override
  String get callStartingRemoteVideo => 'Iniciando vídeo remoto...';

  @override
  String get callRemoteVideoNotArriving => 'O vídeo remoto não está chegando';

  @override
  String get callRemoteVideoBindFailed => 'Não foi possível vincular o fluxo de vídeo remoto';

  @override
  String get callRemoteVideoNoFrames => 'O vídeo remoto foi anexado, mas os quadros não estão sendo renderizados';

  @override
  String get callMinimize => 'Minimizar';

  @override
  String get callStatusCalling => 'Chamando...';

  @override
  String get callStatusRingingRemote => 'A tocar…';

  @override
  String get callStatusIncoming => 'Recebendo...';

  @override
  String get callStatusConnecting => 'Conectando...';

  @override
  String get callStatusReconnecting => 'Reconectando...';

  @override
  String get callStatusEnded => 'Encerrada';

  @override
  String get callVideoCall => 'Chamada de vídeo';

  @override
  String get callControlMute => 'Silenciar';

  @override
  String get callControlSpeaker => 'Alto-falante';

  @override
  String get callControlCamera => 'Câmera';

  @override
  String get callControlFlip => 'Alternar';

  @override
  String get callControlStop => 'Parar';

  @override
  String get callControlShare => 'Compartilhar';

  @override
  String get callControlEnd => 'Encerrar';

  @override
  String get contactActionGeneric => 'Não foi possível concluir a ação. Tente novamente.';

  @override
  String get notificationTitleRoom => 'Sala';

  @override
  String get notificationTitleRequest => 'Solicitação';

  @override
  String get notificationTitleChat => 'Conversa';

  @override
  String get notificationBodyNewMessage => 'Nova mensagem';

  @override
  String get contactLookupUnavailable => 'A busca está indisponível agora. Tente novamente em instantes.';

  @override
  String addContactFailed(Object error) {
    return 'Falha ao adicionar contato: $error';
  }

  @override
  String deleteContactsConfirmTitle(Object count) {
    return 'Excluir $count contato(s)?';
  }

  @override
  String get deleteContactsConfirmBody => 'As conversas não são excluídas.';

  @override
  String get privacyTitle => 'Privacidade';

  @override
  String get blockedUsersSubtitle => 'Usuários bloqueados não podem entregar mensagens para você (aplicado pelo servidor).';

  @override
  String get noBlockedUsers => 'Nenhum usuário bloqueado';

  @override
  String unblockFailed(Object error) {
    return 'Falha ao desbloquear: $error';
  }

  @override
  String get diagIdentity => 'Identidade';

  @override
  String get diagEndpoints => 'Endpoints';

  @override
  String get diagServerBinding => 'Vinculação ao servidor';

  @override
  String get diagMismatch => 'Incompatibilidade: o perfil pertence a outro servidor. Use Configurações → Redefinir perfil.';

  @override
  String get diagStatus => 'Status';

  @override
  String get diagTimestamps => 'Marcas de tempo';

  @override
  String get diagTips => 'Dicas';

  @override
  String get diagTipsBody => 'Se as mensagens falharem com \"profile not found\":\n1) Verifique se os dois telefones usam o mesmo APK/servidor\n2) Adicione o contato novamente escaneando o QR\n3) Se os endpoints mudaram, use Redefinir perfil\n';

  @override
  String get secretlyUser => 'Usuário do Secretly';

  @override
  String get onlineStatus => 'online';

  @override
  String get edit => 'Editar';

  @override
  String get removePhoto => 'Remover foto';

  @override
  String get profileSectionTitle => 'Perfil';

  @override
  String get myNicknameLabel => 'Meu apelido';

  @override
  String get myNicknameHint => 'ex.: Alex';

  @override
  String get includeNicknameInQr => 'Incluir meu apelido no meu QR';

  @override
  String get includeNicknameInQrSubtitle => 'Desativado por padrão para privacidade. Se ativado, quem escanear poderá atribuir um nome automaticamente a você.';

  @override
  String verifyTitle(Object title) {
    return 'Verificar: $title';
  }

  @override
  String get scanVerifyQrTitle => 'Escanear QR de verificação';

  @override
  String qrBelongsAnotherServer(Object server) {
    return 'O QR pertence a outro servidor: $server';
  }

  @override
  String get qrSecretlyIdMismatch => 'O Secretly ID do QR não corresponde a este contato';

  @override
  String get qrMissingDeviceKeyInfo => 'O QR não contém informações do dispositivo/chave';

  @override
  String get deviceNotCachedTapRefresh => 'Dispositivo não armazenado em cache. Toque em Atualizar primeiro.';

  @override
  String get identityKeyMismatch => 'A identity key não corresponde. Não verifique.';

  @override
  String get verifiedSuccess => 'Verificado ✅';

  @override
  String get refreshKeys => 'Atualizar Keys';

  @override
  String get keysOfflineCannotFetch => 'O serviço Keys está offline. Não é possível obter as chaves do contato agora.';

  @override
  String get devicesLabel => 'Dispositivos';

  @override
  String get noDeviceKeysCachedYet => 'Ainda não há chaves de dispositivos em cache.';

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
  String get unverifiedLower => 'não verificado';

  @override
  String get keysOfflineIdTemporary => 'O serviço Keys está offline. O ID pode ser temporário no modo de desenvolvimento.';

  @override
  String get serverKeysLabel => 'Servidor (Keys)';

  @override
  String get nicknameLabel => 'Apelido';

  @override
  String get identityFingerprintLabel => 'Impressão digital de identidade';

  @override
  String get scanToAddVerifyContact => 'Escaneie para adicionar/verificar este contato';

  @override
  String get mySecretlyId => 'Meu Secretly ID';

  @override
  String get deviceId => 'ID do dispositivo';

  @override
  String get recoveryKit => 'Recovery Kit';

  @override
  String get safeBackupTitle => 'Safe Backup';

  @override
  String get safeBackupSubtitle => 'Safe Backup criptografado armazenado no servidor';

  @override
  String get safeBackupIntro => 'Crie uma cópia criptografada localmente ou no servidor. Você poderá restaurá-la depois a partir de um arquivo ou Secretly ID.';

  @override
  String get safeBackupUploadNow => 'Enviar backup agora';

  @override
  String get safeBackupRestoreFromServer => 'Restaurar do servidor';

  @override
  String get safeBackupRestoreTitle => 'Restaurar do backup no servidor';

  @override
  String get safeBackupRestoreConfirmTitle => 'Restaurar conta?';

  @override
  String get safeBackupRestoreConfirmBody => 'Isso removerá conversas/contatos locais deste dispositivo e restaurará a conta a partir do backup selecionado. O app será reiniciado automaticamente.';

  @override
  String get safeBackupUploaded => 'Backup enviado';

  @override
  String get safeBackupUploadFailed => 'Falha ao enviar backup';

  @override
  String safeBackupUploadFailedWithError(Object error) {
    return 'Falha ao enviar backup: $error';
  }

  @override
  String get safeBackupNotFound => 'Nenhum backup no servidor foi encontrado para este Secretly ID';

  @override
  String get exportRecoveryKit => 'Exportar Recovery Kit';

  @override
  String get exportRecoveryKitSubtitle => 'QR criptografado para recuperação da conta';

  @override
  String get restoreRecoveryKit => 'Restaurar pelo Recovery Kit';

  @override
  String get restoreRecoveryKitSubtitle => 'Apaga os dados locais e restaura este Secretly ID';

  @override
  String get recoveryPasswordTitle => 'Senha do Recovery Kit';

  @override
  String get password => 'Senha';

  @override
  String get confirmPassword => 'Confirmar senha';

  @override
  String get export => 'Exportar';

  @override
  String get scanQr => 'Escanear QR';

  @override
  String get invalidRecoveryKit => 'Recovery Kit inválido';

  @override
  String get wrongPassword => 'Senha incorreta';

  @override
  String get restoreConfirmTitle => 'Restaurar conta?';

  @override
  String get restoreConfirmBody => 'Isso removerá conversas/contatos locais deste dispositivo e restaurará a conta pelo Recovery Kit.';

  @override
  String get restore => 'Restaurar';

  @override
  String get darkTheme => 'Tema escuro';

  @override
  String get darkThemeSubtitle => 'Usar o mesmo tom de destaque no modo escuro.';

  @override
  String get blockUnverified => 'Bloquear envio para contatos não verificados';

  @override
  String get blockUnverifiedSubtitle => 'Modo estrito: em conversas individuais, enviar apenas a contatos cujas chaves você mesmo conferiu. Não se aplica a grupos.';

  @override
  String get blockedUsers => 'Usuários bloqueados';

  @override
  String get resetProfile => 'Redefinir perfil';

  @override
  String get resetProfileSubtitle => 'Corrige incompatibilidade de servidor/conta criando um novo Secretly ID';

  @override
  String get resetProfileDialogTitle => 'Redefinir perfil?';

  @override
  String get resetProfileDialogBody => 'Isso removerá conversas/contatos/solicitações locais deste dispositivo e criará um novo Secretly ID.\n\nUse isto quando você trocar de APK/servidor e as mensagens começarem a falhar.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get ok => 'OK';

  @override
  String get add => 'Adicionar';

  @override
  String get delete => 'Excluir';

  @override
  String get clear => 'Limpar';

  @override
  String get block => 'Bloquear';

  @override
  String get unblock => 'Desbloquear';

  @override
  String get accept => 'Aceitar';

  @override
  String get verify => 'Verificar';

  @override
  String get menu => 'Menu';

  @override
  String get search => 'Buscar';

  @override
  String get queryLabel => 'Consulta';

  @override
  String get messageHint => 'Mensagem';

  @override
  String get notificationActionMarkRead => 'Marcar como lida';

  @override
  String get addCaption => 'Adicionar legenda';

  @override
  String get uploadCanceled => 'Envio cancelado';

  @override
  String get attachmentFinalizeTimeout => 'A rede está instável: o envio terminou, mas a confirmação expirou. Tente novamente.';

  @override
  String get attachmentTransferUnavailable => 'Não foi possível transferir o anexo agora. Verifique internet/servidor e tente novamente.';

  @override
  String get startupRetry => 'Tentar novamente';

  @override
  String get onboardingBackupLater => 'A cópia de segurança ainda não está ativa — o seu perfil ainda está a ser criado. Ative-a mais tarde nas Definições.';

  @override
  String get keepMediaTitle => 'Guardar multimédia no dispositivo';

  @override
  String get keepMediaForever => 'Sempre';

  @override
  String get keepMediaMonth => '1 mês';

  @override
  String get keepMediaWeek => '1 semana';

  @override
  String get keepMediaHint => 'Fotos, vídeos e ficheiros transferidos mais antigos são removidos do telemóvel. As mensagens ficam; o que já não está no servidor (mais de 7 dias) e o que enviou é removido de vez.';

  @override
  String get chatMediaTitle => 'Multimédia por conversa';

  @override
  String get chatMediaShow => 'Calcular por conversa';

  @override
  String chatMediaFilesCount(int count) {
    return '$count ficheiros';
  }

  @override
  String get chatMediaDeleteTitle => 'Eliminar a multimédia da conversa?';

  @override
  String get chatMediaDeleteBody => 'Fotos, vídeos e ficheiros transferidos desta conversa serão removidos do telemóvel; as mensagens ficam. O que ainda estiver no servidor (até 7 dias) pode ser transferido de novo; o resto — o que enviou e o mais antigo — é removido de vez.';

  @override
  String get chatMediaDeleteConfirm => 'Eliminar';

  @override
  String get chatMediaEmpty => 'Não há multimédia transferida nas conversas';

  @override
  String galleryShowMore(int count) {
    return 'Mostrar mais (faltam $count)';
  }

  @override
  String get autoDownloadCellularTitle => 'Transferência automática com dados móveis';

  @override
  String get autoDownloadEverything => 'Tudo';

  @override
  String get autoDownloadUpTo15Mb => 'Fotos, vídeos e ficheiros até 15 MB';

  @override
  String get autoDownloadPhotosOnly => 'Só fotos';

  @override
  String get autoDownloadNothing => 'Nada além de mensagens de voz';

  @override
  String get autoDownloadHint => 'Por Wi-Fi transfere-se tudo. O que ficar adiado é transferido quando estiver em Wi-Fi ou quando o abrir. Os ficheiros ficam no servidor 7 dias.';

  @override
  String get uploadNotSentTapToRetry => 'Não enviado — toque para tentar novamente';

  @override
  String get uploadRetry => 'Tentar novamente';

  @override
  String get attachmentExpiredOnServer => 'O ficheiro já não está no servidor: é guardado durante 7 dias.';

  @override
  String get attachmentServerRejectedSize => 'O ficheiro é demasiado grande para o servidor. Envie um mais pequeno ou divida-o.';

  @override
  String get attachmentServerStorageFull => 'O servidor está com pouco espaço neste momento. Tente mais tarde.';

  @override
  String get attachmentUploadQuotaExceeded => 'Atingiu o limite de armazenamento de ficheiros. Os ficheiros são guardados durante 7 dias — tente mais tarde.';

  @override
  String get attachmentSendUnavailable => 'O envio de anexos ainda não está pronto. Tente novamente.';

  @override
  String get attachmentContactSyncPending => 'Aguardando sincronização da identidade do contato. Peça ao contato para enviar mais uma mensagem e tente novamente.';

  @override
  String get attachmentContactBlocked => 'Este contato está bloqueado.';

  @override
  String get attachmentRecipientNotFound => 'O perfil do destinatário não foi encontrado neste servidor. Verifique o Secretly ID e confirme se os dois dispositivos usam o mesmo servidor.';

  @override
  String get attachmentRecipientNoDevices => 'O destinatário ainda não tem dispositivos registrados. Peça ao contato para abrir o Secretly e tente novamente.';

  @override
  String get attachmentNoDeliverableDevices => 'Não foi possível entregar o anexo a nenhum dispositivo do destinatário. Tente novamente.';

  @override
  String get attachmentActionGeneric => 'Não foi possível enviar o anexo. Tente novamente.';

  @override
  String get send => 'Enviar';

  @override
  String get attach => 'Anexar';

  @override
  String get photo => 'Foto';

  @override
  String get video => 'Vídeo';

  @override
  String get file => 'Arquivo';

  @override
  String get music => 'Música';

  @override
  String get attachment => 'Anexo';

  @override
  String get downloading => 'Baixando…';

  @override
  String downloadFailed(Object error) {
    return 'Falha no download: $error';
  }

  @override
  String savedTo(Object path) {
    return 'Salvo em: $path';
  }

  @override
  String get noMessagesYet => 'Ainda não há mensagens';

  @override
  String get decrypting => 'Descriptografando…';

  @override
  String get uploading => 'Enviando…';

  @override
  String get uploadTimedOut => 'O envio excedeu o tempo limite. Verifique internet/servidor e tente novamente.';

  @override
  String uploadingBytes(Object sent, Object total) {
    return 'Enviados $sent / $total bytes';
  }

  @override
  String get requestsInfo => 'Esta conversa está em Solicitações. Aceite para responder ou bloqueie para ignorar.';

  @override
  String get verifyRequired => 'Verificação obrigatória';

  @override
  String get verifyContact => 'Verificar contato';

  @override
  String get muteNotifications => 'Silenciar notificações';

  @override
  String get unmuteNotifications => 'Ativar notificações';

  @override
  String get setContactPhoto => 'Definir foto do contato';

  @override
  String get removeContactPhoto => 'Remover foto do contato';

  @override
  String get blockUser => 'Bloquear usuário';

  @override
  String get unblockUser => 'Desbloquear usuário';

  @override
  String get deleteChat => 'Excluir conversa';

  @override
  String get missingRecipient => 'Destinatário ausente';

  @override
  String get contactNotVerified => 'O código de segurança mudou. Confira-o para continuar a escrever.';

  @override
  String get safetyNumberChangedTitle => 'O código de segurança mudou';

  @override
  String get safetyNumberChangedBody => 'Você já tinha conferido o código deste contato. Agora as chaves são novas — costuma acontecer depois de reinstalar o app ou trocar de telefone. A conversa continua criptografada de qualquer forma. Compare o código de novo se quiser ter certeza de que ainda é a mesma pessoa.';

  @override
  String get safetyNumberStrictBody => 'Você ativou “Bloquear envio a não verificados”. Compare o código deste contato para enviar mensagens.';

  @override
  String get sendAnyway => 'Enviar mesmo assim';

  @override
  String get alsoDeleteChat => 'Excluir conversa também';

  @override
  String get unblockUserConfirmTitle => 'Desbloquear usuário?';

  @override
  String get blockUserConfirmTitle => 'Bloquear usuário?';

  @override
  String get deleteChatConfirmTitle => 'Excluir conversa?';

  @override
  String get deleteChatConfirmBody => 'Isso remove a conversa apenas deste dispositivo.';

  @override
  String attachFailed(Object error) {
    return 'Falha ao anexar: $error';
  }

  @override
  String sendFailed(Object error) {
    return 'Falha ao enviar: $error';
  }

  @override
  String actionFailed(Object error) {
    return 'Falha na ação: $error';
  }

  @override
  String get roomPolicyNotMember => 'Você não é mais participante desta sala.';

  @override
  String get roomPolicyAdminsOnly => 'Apenas proprietários e administradores da sala podem fazer isso.';

  @override
  String get roomPolicyTextMessagesDisabled => 'Seu papel não pode enviar mensagens de texto nesta sala.';

  @override
  String get roomPolicyMediaDisabled => 'Seu papel não pode enviar mídia nesta sala.';

  @override
  String get roomPolicyReactionsDisabled => 'As reações estão desativadas nesta sala.';

  @override
  String get roomPolicyReactionNotAllowed => 'Esta reação não é permitida nesta sala.';

  @override
  String get roomPolicyPinDenied => 'Apenas administradores podem fixar mensagens nesta sala.';

  @override
  String get roomPolicyAddMembersDenied => 'Apenas administradores podem adicionar participantes a esta sala.';

  @override
  String get roomPolicyChangeInfoDenied => 'Apenas administradores podem alterar o perfil do grupo.';

  @override
  String roomPolicySlowMode(Object seconds) {
    return 'O modo lento está ativado. Tente novamente em ${seconds}s.';
  }

  @override
  String get noMatches => 'Nenhum resultado';

  @override
  String attachmentTooLarge(Object mb) {
    return 'O anexo é grande demais ($mb MB).';
  }

  @override
  String get attachmentFileMissing => 'O arquivo não está mais disponível.';

  @override
  String foundPrefix(Object hit) {
    return 'Encontrado: $hit';
  }

  @override
  String get contactDetailsChat => 'Conversa';

  @override
  String get contactDetailsSound => 'Som';

  @override
  String get contactDetailsCall => 'Chamada';

  @override
  String get contactDetailsVideo => 'Vídeo';

  @override
  String get contactDetailsUsernameLabel => 'Nome de usuário';

  @override
  String get contactDetailsAddToContacts => 'Adicionar aos contatos';

  @override
  String get contactDetailsMediaTab => 'Mídia';

  @override
  String get contactDetailsFilesTab => 'Arquivos';

  @override
  String get contactDetailsNoMedia => 'Sem mídia';

  @override
  String get contactDetailsNoFiles => 'Sem arquivos';

  @override
  String get contactDetailsStatusRecently => 'visto recentemente';

  @override
  String contactDetailsStatusAt(Object time) {
    return 'visto às $time';
  }

  @override
  String get contactDetailsAutoDelete => 'Exclusão automática';

  @override
  String get contactDetailsShareContact => 'Compartilhar contato';

  @override
  String get contactDetailsEditContact => 'Editar contato';

  @override
  String get contactDetailsDeleteContact => 'Excluir contato';

  @override
  String get contactDetailsSendGift => 'Enviar presente';

  @override
  String get contactDetailsStartSecretChat => 'Iniciar conversa secreta';

  @override
  String get contactDetailsCreateShortcut => 'Criar atalho';

  @override
  String get contactDetailsNameLabel => 'Nome';

  @override
  String get contactDetailsSave => 'Salvar';

  @override
  String get contactDetailsDeleteConfirmTitle => 'Excluir contato?';

  @override
  String get contactAutoDeleteOff => 'Desativado';

  @override
  String get contactAutoDelete1Day => '24 horas';

  @override
  String get contactAutoDelete7Days => '7 dias';

  @override
  String get contactAutoDelete30Days => '30 dias';

  @override
  String get contactEditTitle => 'Editar contato';

  @override
  String get contactEditDone => 'CONCLUÍDO';

  @override
  String get contactEditNameLabel => 'Nome';

  @override
  String get contactEditAssignEmoji => 'Atribuir emoji';

  @override
  String get contactEditClearEmoji => 'Limpar emoji';

  @override
  String get contactEditSetPhoto => 'Definir foto';

  @override
  String get chatMenuReply => 'Responder';

  @override
  String get chatMenuCopy => 'Copiar';

  @override
  String get chatMenuForward => 'Encaminhar';

  @override
  String get chatMenuPin => 'Fixar';

  @override
  String get chatMenuDelete => 'Excluir';

  @override
  String get reset => 'Redefinir';

  @override
  String get diagnostics => 'Diagnóstico';

  @override
  String get diagnosticsSubtitle => 'Status, vinculação, marcas de tempo';

  @override
  String get sendLater => 'Enviar mais tarde';

  @override
  String get sendSilently => 'Enviar sem som';

  @override
  String scheduledSendToday(Object time) {
    return 'Enviar hoje às $time';
  }

  @override
  String scheduledSendOn(Object date, Object time) {
    return 'Enviar em $date às $time';
  }

  @override
  String get repeatNever => 'Nunca';

  @override
  String get repeat => 'Repetir';

  @override
  String get onboardingBackTooltip => 'Voltar';

  @override
  String get onboardingWelcomeTitle => 'Bem-vindo!';

  @override
  String get onboardingWelcomeSubtitle => 'Um mensageiro de nova geração.\nPrivacidade desde a conceção.';

  @override
  String get onboardingCreateAccount => 'Criar nova conta';

  @override
  String get onboardingAlreadyHaveAccount => 'Já tenho uma conta';

  @override
  String get onboardingFeatureE2eTitle => 'Cifragem E2E';

  @override
  String get onboardingFeatureE2eBody => 'As mensagens são cifradas no seu dispositivo. Só você tem as chaves.';

  @override
  String get onboardingFeaturePrivacyTitle => 'Sem dados pessoais';

  @override
  String get onboardingFeaturePrivacyBody => 'Sem número de telefone. Sem ligação a dados pessoais.';

  @override
  String get onboardingFeatureRelayTitle => 'O servidor não lê';

  @override
  String get onboardingFeatureRelayBody => 'O servidor apenas encaminha mensagens cifradas e apaga-as após a entrega.';

  @override
  String get onboardingProfileTitle => 'O seu perfil';

  @override
  String get onboardingProfileSubtitle => 'Como outros utilizadores o verão';

  @override
  String get onboardingProfileNameSection => 'Nome do perfil';

  @override
  String get onboardingProfileNameHint => 'O seu nome ou pseudónimo';

  @override
  String get onboardingNotificationsSection => 'Notificações';

  @override
  String get onboardingMessageNotificationsTitle => 'Notificações de mensagens';

  @override
  String get onboardingMessageNotificationsSubtitle => 'Receber notificações push do Secretly';

  @override
  String get onboardingIncomingCallsTitle => 'Chamadas recebidas';

  @override
  String get onboardingIncomingCallsSubtitle => 'Aceitar chamadas de contactos';

  @override
  String get continueAction => 'Continuar';

  @override
  String get onboardingBackupSaveFailed => 'Não foi possível guardar as definições da cópia de segurança';

  @override
  String get backupPasswordRequirements => 'Use pelo menos 8 caracteres ASCII, uma letra maiúscula e um carácter especial. Sem espaços no início ou no fim.';

  @override
  String backupPasswordTooShort(Object minLength) {
    return 'A palavra-passe deve ter pelo menos $minLength caracteres.';
  }

  @override
  String backupPasswordTooLong(Object maxLength) {
    return 'A palavra-passe não deve ter mais de $maxLength caracteres.';
  }

  @override
  String get backupPasswordNonAscii => 'Use apenas letras latinas, dígitos e símbolos ASCII.';

  @override
  String get backupPasswordOuterWhitespace => 'Remova espaços no início ou no fim da palavra-passe.';

  @override
  String get backupPasswordMissingUppercase => 'Adicione pelo menos uma letra maiúscula A-Z.';

  @override
  String get backupPasswordMissingSpecial => 'Adicione pelo menos um carácter especial, como !, # ou ?.';

  @override
  String get onboardingBackupPasswordTitle => 'Palavra-passe da cópia de segurança';

  @override
  String get onboardingPasswordsDoNotMatch => 'As palavras-passe não coincidem';

  @override
  String get onboardingBackupTitle => 'Cópias de segurança';

  @override
  String get onboardingBackupSubtitle => 'Proteja as suas conversas contra perda de dados.\nMesmo ao mudar de dispositivo.';

  @override
  String get onboardingAutoBackupSection => 'Cópia automática';

  @override
  String get onboardingAutoBackupTitle => 'Cópia automática';

  @override
  String get onboardingAutoBackupSubtitle => 'Guardar automaticamente uma cópia de segurança';

  @override
  String get onboardingStorageTypeSection => 'Tipo de armazenamento';

  @override
  String get onboardingBackupMediaTitle => 'Guardar multimédia';

  @override
  String get onboardingBackupMediaSubtitle => 'Fotografias, vídeos, ficheiros e avatares são incluídos apenas em cópias locais';

  @override
  String get onboardingFrequencySection => 'Frequência';

  @override
  String get onboardingEnterSecretly => 'Entrar no Secretly';

  @override
  String get onboardingSkipBackup => 'Ignorar configuração da cópia';

  @override
  String get onboardingSecretlyIdCopied => 'Secretly ID copiado';

  @override
  String get onboardingRegistrationCompleteTitle => 'Registo concluído';

  @override
  String get onboardingRegistrationCompleteSubtitle => 'Guarde agora o seu Secretly ID. Vai precisar dele para restaurar a conta e a cópia de segurança num novo dispositivo.';

  @override
  String get onboardingYourSecretlyId => 'O seu Secretly ID';

  @override
  String get onboardingCopyId => 'Copiar ID';

  @override
  String get onboardingRecoveryWarning => 'Sem o Secretly ID e a palavra-passe da cópia, será impossível restaurar a cópia do servidor. Guarde o ID num local seguro e não se esqueça da palavra-passe.';

  @override
  String get onboardingStorageCloud => 'Nuvem';

  @override
  String get onboardingStorageCloudSubtitle => 'No servidor Secretly';

  @override
  String get onboardingStorageLocal => 'Local';

  @override
  String get onboardingStorageLocalSubtitle => 'Neste dispositivo';

  @override
  String get onboardingInterval6Hours => '6 horas';

  @override
  String get onboardingInterval12Hours => '12 horas';

  @override
  String get onboardingIntervalEveryDay => 'Todos os dias';

  @override
  String get onboardingIntervalEvery3Days => 'A cada 3 dias';

  @override
  String get onboardingIntervalWeekly => 'Uma vez por semana';

  @override
  String get onboardingBackupLocalCandidate => 'Cópia local do Secretly';

  @override
  String get onboardingDownloads => 'Transferências';

  @override
  String get onboardingDeviceFolder => 'Pasta do dispositivo';

  @override
  String get onboardingNoBackupsFound => 'Não foram encontradas cópias neste dispositivo';

  @override
  String get onboardingFoundBackups => 'Cópias encontradas';

  @override
  String get onboardingNoBackupsFoundBody => 'O Secretly verificou as cópias locais da app e a pasta Transferências. Se o ficheiro estiver noutro local, escolha-o manualmente.';

  @override
  String get chooseManually => 'Escolher manualmente';

  @override
  String get onboardingChooseBackupFileTitle => 'Escolha um ficheiro de cópia do Secretly';

  @override
  String get onboardingReadBackupFailed => 'Não foi possível ler o ficheiro da cópia';

  @override
  String get onboardingServerBackupNotFound => 'A cópia não foi encontrada no servidor';

  @override
  String get onboardingRestoreThisBackupTitle => 'Restaurar esta cópia?';

  @override
  String get onboardingRestoreThisBackupBody => 'Os dados locais atuais neste dispositivo serão substituídos.';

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
    return 'Mensagens: $count';
  }

  @override
  String onboardingChatsSummary(Object count) {
    return 'Conversas: $count';
  }

  @override
  String onboardingMediaFilesSummary(Object count) {
    return 'Ficheiros multimédia: $count';
  }

  @override
  String get onboardingBrokenBackup => 'Ficheiro de cópia danificado ou inválido';

  @override
  String get onboardingRestoreFailed => 'Falha ao restaurar. Tente novamente.';

  @override
  String get onboardingRestoreLoginTitle => 'Entrar na sua conta';

  @override
  String get onboardingRestoreLoginSubtitle => 'Restaure conversas e definições\na partir de uma cópia criada anteriormente.';

  @override
  String get onboardingRestoreMediaSubtitle => 'Para futuras cópias locais: fotografias, vídeos, ficheiros e avatares serão adicionados apenas se isto estiver ativo.';

  @override
  String get onboardingRestoreFromCloudTitle => 'Da nuvem Secretly';

  @override
  String get onboardingRestoreFromCloudSubtitle => 'Introduza o Secretly ID e a palavra-passe da cópia; os dados serão transferidos do servidor';

  @override
  String get onboardingRestoreFromDeviceTitle => 'Encontrar cópia neste dispositivo';

  @override
  String get onboardingRestoreFromDeviceSubtitle => 'O Secretly verificará automaticamente cópias locais e Transferências';

  @override
  String get onboardingRestoring => 'A restaurar...';

  @override
  String get onboardingRestoreFromServerTitle => 'Restaurar do servidor';

  @override
  String get callRecordOutgoingVideoCall => 'Videochamada efetuada';

  @override
  String get callRecordOutgoingCall => 'Chamada efetuada';

  @override
  String get callRecordIncomingVideoCall => 'Videochamada recebida';

  @override
  String get callRecordIncomingCall => 'Chamada recebida';

  @override
  String get callRecordMissedCall => 'Chamada perdida';

  @override
  String get callRecordDeclinedCall => 'Chamada recusada';

  @override
  String get callRecordBusy => 'Ocupado';

  @override
  String get callRecordFailed => 'Falha na chamada';

  @override
  String get callRecordCanceled => 'Chamada cancelada';

  @override
  String get callRecordNoAnswer => 'Sem resposta';

  @override
  String get callRecordOngoing => 'Chamada em curso';

  @override
  String get safeBackupInvalidBackup => 'Backup do Secretly inválido';

  @override
  String get recoveryKitPrepareFailed => 'Não foi possível preparar um Recovery Kit neste dispositivo.';

  @override
  String safeBackupPreviewProfileId(String profileId) {
    return 'ID no Secretly: $profileId';
  }

  @override
  String safeBackupPreviewContacts(int count) {
    return 'Contatos: $count';
  }

  @override
  String safeBackupPreviewServer(String server) {
    return 'Servidor: $server';
  }

  @override
  String get safeBackupPreviewTitle => 'Pré-visualização do backup:';

  @override
  String get safeBackupSavedToFiles => 'Cópia de segurança guardada';

  @override
  String get safeBackupExportCanceled => 'Exportação do backup cancelada';

  @override
  String safeBackupExportFailed(Object error) {
    return 'Falha ao exportar o backup: $error';
  }

  @override
  String get safeBackupCreateDialogTitle => 'Criar backup';

  @override
  String get safeBackupServerDestination => 'Backup no servidor';

  @override
  String get safeBackupLocalDestination => 'Backup local';

  @override
  String get safeBackupRestoreDialogTitle => 'Restaurar backup';

  @override
  String get safeBackupRestoreFromDevice => 'Restaurar do dispositivo';

  @override
  String get safeBackupDownloadsLocation => 'Downloads';

  @override
  String get safeBackupDeviceFolderLocation => 'Pasta do dispositivo';

  @override
  String get safeBackupChooseManualHint => 'O Secretly verificou automaticamente os backups locais do app e a pasta Downloads. Se o arquivo estiver em outro lugar, você pode escolhê-lo manualmente.';

  @override
  String get safeBackupChooseManually => 'Escolher manualmente';

  @override
  String safeBackupReadFileFailed(Object error) {
    return 'Não foi possível ler o arquivo de backup: $error';
  }

  @override
  String get safeBackupFrequencyTitle => 'Frequência de salvamento';

  @override
  String get saveAction => 'Salvar';

  @override
  String get safeBackupEnableAutoTitle => 'Ativar backup automático';

  @override
  String get safeBackupEnableAutoSubtitle => 'Roda no app quando há conexão; criptografado com sua senha';

  @override
  String get safeBackupUploadToServer => 'Enviar ao servidor';

  @override
  String get safeBackupSaveOnDevice => 'Salvar neste dispositivo';

  @override
  String get safeBackupPasswordConfigured => 'Senha do backup automático: configurada';

  @override
  String get safeBackupPasswordNotSet => 'Senha do backup automático: não definida';

  @override
  String get safeBackupPasswordSaved => 'Senha do backup automático salva';

  @override
  String genericFailed(Object error) {
    return 'Falha: $error';
  }

  @override
  String get safeBackupSetPassword => 'Definir senha';

  @override
  String get safeBackupPasswordRemoved => 'Senha do backup automático removida';

  @override
  String get safeBackupClearPassword => 'Limpar senha';

  @override
  String get safeBackupRunRequested => 'Backup automático solicitado';

  @override
  String get safeBackupRunNow => 'Executar backup automático agora';

  @override
  String safeBackupLastAutoBackup(String time) {
    return 'Último backup automático: $time';
  }

  @override
  String get safeBackupLastAutoBackupNever => 'Último backup automático: nunca';

  @override
  String safeBackupLastDeviceBackup(String time) {
    return 'Último backup do dispositivo: $time';
  }

  @override
  String safeBackupLastAutoBackupError(Object error) {
    return 'Erro do backup automático: $error';
  }

  @override
  String get securityScopeAppObject => 'o app';

  @override
  String get securityScopePersonalObject => 'conversas pessoais';

  @override
  String get securityUnlockAppTitle => 'Desbloqueie o app';

  @override
  String get securityUnlockPersonalTitle => 'Desbloqueie as conversas pessoais';

  @override
  String get securityUnlockFingerprintAutoSubtitle => 'O desbloqueio por impressão digital começa automaticamente. Se necessário, use sua senha abaixo.';

  @override
  String get securityUnlockBiometricPatternAutoSubtitle => 'A biometria nativa começa automaticamente primeiro. Se necessário, use seu padrão abaixo.';

  @override
  String get securityUnlockNativeSubtitle => 'Confirme o acesso com a autenticação nativa do dispositivo.';

  @override
  String securityUnlockPasswordSubtitle(String scopeName) {
    return 'Digite sua senha para abrir $scopeName.';
  }

  @override
  String securityUnlockPatternSubtitle(String scopeName) {
    return 'Desenhe seu padrão para acessar $scopeName.';
  }

  @override
  String get securityUnlockBiometricSubtitle => 'Confirme sua identidade com a autenticação nativa do dispositivo.';

  @override
  String get securityUnlockAppBiometricReason => 'Autentique-se para desbloquear o app';

  @override
  String get securityUnlockPersonalBiometricReason => 'Autentique-se para abrir as conversas pessoais';

  @override
  String get securityUnlockPasswordMismatch => 'A senha não corresponde. Tente novamente.';

  @override
  String get securityUnlockPatternMismatch => 'O padrão não corresponde.';

  @override
  String get securityUnlockNativeIncomplete => 'A autenticação nativa não foi concluída.';

  @override
  String get securityPasswordContinueHint => 'Digite sua senha para continuar';

  @override
  String get securityUseFingerprint => 'Usar impressão digital';

  @override
  String get securityUsePassword => 'Usar senha';

  @override
  String get securityClearPattern => 'Limpar padrão';

  @override
  String get securityConnectFourDots => 'Conecte pelo menos 4 pontos.';

  @override
  String get securityPasswordMinFourChars => 'Use pelo menos 4 caracteres.';

  @override
  String get securityPasswordsMismatchFull => 'As senhas não correspondem.';

  @override
  String securityPasswordSetupTitle(String scopeName) {
    return 'Senha para $scopeName';
  }

  @override
  String get securityPasswordSetupDescription => 'A senha é armazenada apenas no cofre seguro do dispositivo.';

  @override
  String get securityNewPassword => 'Nova senha';

  @override
  String get securityRepeatPassword => 'Repita a senha';

  @override
  String get securitySavePassword => 'Salvar senha';

  @override
  String get securityPatternSetupInstruction => 'Desenhe um padrão com pelo menos 4 pontos.';

  @override
  String get securityPatternSetupRepeat => 'Repita o padrão para confirmar.';

  @override
  String get securityPatternMinFourDots => 'Use pelo menos 4 pontos.';

  @override
  String get securityPatternMismatchStartOver => 'Os padrões não correspondem. Comece novamente.';

  @override
  String securityPatternSetupTitle(String scopeName) {
    return 'Padrão para $scopeName';
  }

  @override
  String get securityStartOver => 'Começar novamente';

  @override
  String get securityTitle => 'Segurança';

  @override
  String get securityNativeAuthentication => 'Autenticação nativa';

  @override
  String get securityReady => 'Pronto';

  @override
  String get securityUnavailable => 'Indisponível';

  @override
  String get securityNativeAvailableDescription => 'Usada para Face ID, impressão digital e autenticação nativa do dispositivo.';

  @override
  String get securityNativeUnavailableDescription => 'A biometria ou autenticação nativa do dispositivo não está disponível agora.';

  @override
  String get securityAppLockTitle => 'Bloqueio do app';

  @override
  String get securityAppLockDescription => 'Protege a entrada no app e pode bloquear novamente quando o app é ocultado.';

  @override
  String get securityPersonalChatsTitle => 'Conversas pessoais';

  @override
  String get securityPersonalChatsDescription => 'Protege a seção Pessoal oculta e a entrada direta em conversas pessoais.';

  @override
  String get securityAuthEnableAppLockReason => 'Autentique-se para ativar o bloqueio do app';

  @override
  String get securityAuthChangeSettingsReason => 'Autentique-se para alterar as configurações de segurança';

  @override
  String get securityAuthProtectPersonalReason => 'Autentique-se para proteger conversas pessoais';

  @override
  String get securityAuthChangePersonalReason => 'Autentique-se para alterar a proteção das conversas pessoais';

  @override
  String get securityNativeUnavailableError => 'A autenticação nativa não está disponível neste dispositivo.';

  @override
  String get securityBiometricCancelled => 'A confirmação biométrica foi cancelada.';

  @override
  String get securityProtectionMode => 'Modo de proteção';

  @override
  String get securityProtectionModeSubtitle => 'Escolha como o acesso deve ser protegido.';

  @override
  String get securityProtectionModeDescription => 'Senhas e padrões são armazenados apenas como hashes fortes no secure storage. A biometria usa a tela nativa do sistema.';

  @override
  String get securityProtectionOff => 'Desativado';

  @override
  String get securityProtectionOffDescription => 'Acesso sem proteção extra.';

  @override
  String get securityPasswordModeDescription => 'Uma senha dedicada para desbloquear o acesso.';

  @override
  String get securityPatternModeTitle => 'Padrão';

  @override
  String get securityPatternModeDescription => 'Um padrão de pontos semelhante ao bloqueio do Android.';

  @override
  String get securityNativePromptDescription => 'A tela nativa de Face ID, impressão digital ou autenticação do sistema do dispositivo.';

  @override
  String get securityRelockAfterHidden => 'Bloquear novamente quando o app for ocultado';

  @override
  String get securityRelockAfterHiddenDescription => 'Se desativado, a proteção só volta após reiniciar totalmente o app.';

  @override
  String get securityGracePeriod => 'Período antes de bloquear novamente';

  @override
  String get securityGraceUnavailable => 'Indisponível enquanto o bloqueio em segundo plano estiver desativado.';

  @override
  String securityAllowQuickUnlockWith(String method) {
    return 'Permitir desbloqueio rápido com $method';
  }

  @override
  String get securityQuickUnlockSubtitle => 'Mantém a senha ou o padrão como principal método reserva.';

  @override
  String get securityChangePassword => 'Alterar senha';

  @override
  String get securityChangePattern => 'Alterar padrão';

  @override
  String get securityChangeCredentialSubtitle => 'A proteção atual será atualizada assim que o novo segredo for confirmado.';

  @override
  String get securityProtectionActivated => 'A proteção foi ativada imediatamente.';

  @override
  String get securityLockNow => 'Bloquear agora';

  @override
  String get securitySaveChanges => 'Salvar alterações';

  @override
  String get securityGraceImmediately => 'Imediatamente';

  @override
  String securityGraceAfterSeconds(int seconds) {
    return 'Depois de $seconds s';
  }

  @override
  String securityGraceAfterMinutes(int minutes) {
    return 'Depois de $minutes min';
  }

  @override
  String get securityStatusLocked => 'Bloqueado';

  @override
  String get securityStatusUnlocked => 'Desbloqueado';

  @override
  String get securityAfterHide => 'Ao ocultar';

  @override
  String securityGracePill(int seconds) {
    return 'Espera $seconds s';
  }

  @override
  String get securityNoProtection => 'Sem proteção';

  @override
  String get securityNativeBiometrics => 'Biometria nativa';

  @override
  String get securityBiometricFaceFingerprint => 'Face ID / impressão digital';

  @override
  String get securityBiometricFingerprint => 'Impressão digital';

  @override
  String get securityBiometricNativeDeviceAuthentication => 'Autenticação nativa do dispositivo';

  @override
  String get devicesLinkOpenFailed => 'Não foi possível abrir o link no navegador.';

  @override
  String get devicesDesktopDescriptionPrefix => 'Você pode entrar no ';

  @override
  String get devicesDesktopAppLink => 'app Secretly para desktop';

  @override
  String get devicesDesktopDescriptionSuffix => ' usando um código QR.';

  @override
  String get devicesFailureTransportBlocked => 'O transporte está bloqueado para o servidor atual. Coloque telefone e desktop no mesmo servidor e tente novamente.';

  @override
  String get devicesFailureIdentityNotServerBacked => 'A identidade do desktop ainda não está registrada no servidor. Tente novamente em alguns segundos.';

  @override
  String get devicesFailureProfileUnavailable => 'O perfil do desktop ainda não está visível no servidor. Mantenha o app aberto e tente novamente.';

  @override
  String get devicesFailureDeviceUnavailable => 'O dispositivo desktop ainda não está visível no servidor. Mantenha o app aberto, atualize o QR e tente novamente.';

  @override
  String get devicesFailureCompanionRequired => 'O acesso companion para desktop não está ativado para este perfil. Ative no telefone principal e tente novamente.';

  @override
  String get devicesFailureCompanionLimit => 'O limite de dispositivos desktop já está em uso para este perfil. Remova um desktop antigo ou aumente os lugares disponíveis.';

  @override
  String get devicesFailurePrimaryRequired => 'Crie a conta principal no telefone primeiro e depois vincule o desktop com QR.';

  @override
  String get devicesFailureInvalidQr => 'Este QR não é um código de autorização de dispositivo.';

  @override
  String get devicesFailureQrExpired => 'O código QR expirou. Gere um novo no desktop.';

  @override
  String get devicesFailureServerMismatch => 'Este QR pertence a outro servidor. Coloque telefone e desktop no mesmo servidor e tente novamente.';

  @override
  String get devicesFailureProfileMismatch => 'O pacote de sincronização aponta para outro perfil. Gere um novo QR e tente novamente.';

  @override
  String get devicesFailureRequestNotFound => 'A solicitação de sincronização do desktop não foi encontrada ou já expirou. Gere um novo QR.';

  @override
  String get devicesFailureSessionExpired => 'A sessão QR expirou. Gere um novo QR e tente novamente.';

  @override
  String get devicesFailureSessionValidation => 'A validação da sessão QR falhou. Gere um novo QR e tente novamente.';

  @override
  String get devicesFailureStateMismatch => 'O estado da solicitação de sincronização não corresponde mais. Gere um novo QR e tente novamente.';

  @override
  String get devicesFailureDeviceMismatch => 'O pacote de sincronização aponta para outro dispositivo. Gere um novo QR e tente novamente.';

  @override
  String get devicesFailureDeclined => 'A entrada foi recusada no telefone principal. Gere um novo QR para tentar novamente.';

  @override
  String get devicesFailureInvalidPayload => 'Pacote de sincronização do desktop inválido. Gere um novo QR e tente novamente.';

  @override
  String get devicesFailureInterrupted => 'A sincronização segura foi interrompida antes de terminar. Gere um novo QR e tente novamente.';

  @override
  String get devicesNewUser => 'Novo usuário';

  @override
  String get devicesNewUserDesktopConfirm => 'Limpar dados locais e preparar este dispositivo desktop para entrada por QR a partir do telefone principal?';

  @override
  String get devicesNewUserMobileConfirm => 'Limpar o perfil local atual e registrar um novo usuário neste dispositivo?';

  @override
  String get devicesCreateAction => 'Criar';

  @override
  String get devicesScanDeviceQr => 'Escanear QR do dispositivo';

  @override
  String get devicesRequestApproved => 'Solicitação aprovada. Pacote de sincronização enviado ao desktop.';

  @override
  String get devicesRequestDeclined => 'Solicitação recusada. O desktop continuará não autenticado.';

  @override
  String get devicesApproveSignInTitle => 'Aprovar entrada neste dispositivo?';

  @override
  String get devicesConfirmSyncPrimary => 'Confirme a sincronização a partir do dispositivo principal (telefone).';

  @override
  String devicesApprovalDeviceOnly(String name) {
    return 'Dispositivo: $name. A aprovação só é permitida a partir do telefone principal.';
  }

  @override
  String get devicesSyncChats => 'Sincronizar conversas';

  @override
  String get devicesSyncSettings => 'Sincronizar configurações';

  @override
  String get devicesSyncMedia => 'Sincronizar mídia';

  @override
  String get devicesDeclineSignIn => 'Recusar entrada';

  @override
  String get devicesApprove => 'Aprovar';

  @override
  String get devicesTitle => 'Dispositivos';

  @override
  String get devicesConnectDevice => 'Conectar dispositivo';

  @override
  String get devicesPrimaryDeviceTitle => 'Este é o dispositivo principal';

  @override
  String get devicesPrimaryDeviceSubtitle => 'A permissão para sincronizar conversas, configurações e mídia é concedida apenas aqui.';

  @override
  String get devicesQrSessionExpiredNewCode => 'A sessão QR expirou. Gere um novo código.';

  @override
  String devicesQrExpiresIn(String time) {
    return 'QR expira em $time';
  }

  @override
  String get devicesWaitingQrScan => 'Aguardando leitura do QR no telefone.';

  @override
  String get devicesQrScannedConfirm => 'QR lido. Confirme a entrada no telefone.';

  @override
  String get devicesApplyingSecureBundle => 'Aplicando pacote de sincronização segura…';

  @override
  String get devicesAuthorizationFailed => 'Falha na autorização. Tente novamente.';

  @override
  String get devicesUnauthenticatedChooseAction => 'Você não está autenticado. Escolha uma ação abaixo.';

  @override
  String get devicesAuthenticated => 'Dispositivo autenticado.';

  @override
  String get devicesDesktopWebAuthorization => 'Autorização Desktop/Web';

  @override
  String get devicesDesktopModeDescription => 'Escolha o modo: registrar um novo usuário ou entrar por QR com aprovação no telefone.';

  @override
  String get devicesCancelQr => 'Cancelar QR';

  @override
  String get devicesRefreshQr => 'Atualizar QR';

  @override
  String get devicesSignInViaQr => 'Entrar por QR';

  @override
  String get devicesOpenPrimaryInstruction => 'Abra o Secretly no telefone principal → Configurações → Dispositivos → Conectar dispositivo.';

  @override
  String get storageSection => 'Armazenamento';

  @override
  String get storageSectionSubtitle => 'Cache e transferências neste dispositivo';

  @override
  String get storageUsageTitle => 'Utilização do armazenamento';

  @override
  String get storageCategoryMedia => 'Cache de multimédia';

  @override
  String get storageCategoryVoiceTranscripts => 'Transcrições de voz';

  @override
  String get storageCategoryVoiceModel => 'Modelo de voz offline';

  @override
  String get storageCategoryStickers => 'Autocolantes';

  @override
  String get storageCategoryEmoji => 'Emojis animados';

  @override
  String get storageCategoryProfileMedia => 'A minha galeria e avatares';

  @override
  String get storageCategoryRecents => 'Ficheiros recentes';

  @override
  String get storageTotal => 'Total';

  @override
  String get storageCalculating => 'A calcular…';

  @override
  String get storageClearCache => 'Limpar cache';

  @override
  String get storageClearCacheHint => 'Remove multimédia em cache, avatares de contactos e emojis animados. A sua galeria, autocolantes e conversas são mantidos; a multimédia é transferida novamente ao visualizar.';

  @override
  String get storageClearing => 'A limpar cache…';

  @override
  String get storageClearedToast => 'Cache limpa';

  @override
  String get storageRemoveVoiceModel => 'Remover modelo de voz offline (140 MB)';

  @override
  String get storageRemoveVoiceModelHint => 'Liberta o modelo de reconhecimento de voz no dispositivo. É transferido novamente de forma automática da próxima vez que transcrever uma mensagem de voz.';

  @override
  String get storageRemoveVoiceModelConfirmTitle => 'Remover modelo de voz?';

  @override
  String get storageRemoveVoiceModelConfirmBody => 'O modelo de reconhecimento de voz de 140 MB será eliminado do dispositivo. É transferido novamente de forma automática da próxima vez que transcrever uma mensagem de voz.';

  @override
  String get storageRemoveVoiceModelConfirm => 'Remover';

  @override
  String get storageVoiceModelNotInstalled => 'Não está instalado nenhum modelo de voz';

  @override
  String get storageVoiceModelRemovedToast => 'Modelo de voz removido';

  @override
  String get backupStateProtected => 'O seu histórico está protegido';

  @override
  String get backupStateUnprotected => 'O seu histórico não está protegido';

  @override
  String get backupStateFailing => 'As cópias estão a falhar';

  @override
  String get backupStateStale => 'A cópia está desatualizada';

  @override
  String get backupStateNone => 'Ainda sem cópia';

  @override
  String backupLastAt(Object time) {
    return 'Última cópia: $time';
  }

  @override
  String get backupIntroHint => 'Uma cópia permite trazer as suas conversas para um novo dispositivo';

  @override
  String get backupAccessUpgradeTitle => 'Guarde a cópia novamente';

  @override
  String get backupAccessUpgradeBody => 'A sua cópia no servidor foi criada no formato antigo: pode ser transferida por quem souber o identificador do perfil. O conteúdo permanece cifrado com a sua palavra-passe, mas uma segunda barreira não faz mal. Guardar novamente acrescenta uma verificação de palavra-passe no próprio servidor.';

  @override
  String get backupAccessUpgradeAction => 'Guardar novamente';

  @override
  String get backupSectionAutomatic => 'Automático';

  @override
  String get backupAutoToggle => 'Copiar automaticamente';

  @override
  String get backupPassword => 'Palavra-passe';

  @override
  String get backupPasswordSet => 'Definida';

  @override
  String get backupPasswordNotSet => 'Por definir';

  @override
  String get backupPasswordSaved => 'Palavra-passe guardada';

  @override
  String get backupWhere => 'Onde';

  @override
  String get backupHowOften => 'Com que frequência';

  @override
  String get backupIncludeMedia => 'Incluir multimédia';

  @override
  String get backupAutoFooter => 'A cópia é cifrada com a sua palavra-passe. Sem ela nada pode ser restaurado — guarde-a em segurança. A multimédia nunca é enviada para o servidor.';

  @override
  String get backupNow => 'Copiar agora';

  @override
  String get backupSectionRestore => 'Restaurar';

  @override
  String get backupRestoreAction => 'Restaurar a partir de uma cópia';

  @override
  String get backupRestoreFooter => 'Substitui as conversas e definições deste dispositivo pelo conteúdo da cópia.';

  @override
  String get backupSectionKey => 'Chave do Secretly ID';

  @override
  String get backupKeyShow => 'Mostrar a chave';

  @override
  String get backupKeyRestore => 'Restaurar com uma chave';

  @override
  String get backupKeyFooter => 'Restaura apenas o seu Secretly ID — não contém conversas. Restaurar com uma chave apaga os dados locais.';

  @override
  String get backupDestServerDevice => 'Servidor e dispositivo';

  @override
  String get backupDestServer => 'Servidor';

  @override
  String get backupDestDevice => 'Dispositivo';

  @override
  String get backupDestNone => 'Por escolher';

  @override
  String get backupDestServerOnly => 'Apenas servidor';

  @override
  String get backupDestDeviceOnly => 'Apenas dispositivo';

  @override
  String get backupTileOff => 'Desligado — o seu histórico não está protegido';

  @override
  String get backupTilePending => 'Ligado, mas ainda não foi executado';

  @override
  String get backupTileFailing => 'Não está a funcionar — verifique';

  @override
  String get backupTileStale => 'Sem atualização há algum tempo';

  @override
  String get backupPasswordChange => 'Alterar palavra-passe';

  @override
  String get backupPasswordRemove => 'Remover palavra-passe';

  @override
  String get chatUndecryptablePending => 'Chegou uma mensagem, mas ainda não pode ser lida — a restaurar a sessão segura…';

  @override
  String get liquidGlassTitle => 'Vidro líquido';

  @override
  String get liquidGlassSubtitle => 'Barras e ilhas com refração. Desligue para o material simples — gasta menos energia e aquece menos.';

  @override
  String get billingPendingTitle => 'A aguardar o pagamento';

  @override
  String get billingPendingBody => 'O pedido foi criado, mas o pagamento ainda não está confirmado. Conclua o pagamento com o método escolhido — o Premium será ativado sozinho.';

  @override
  String get callsHideAddressTitle => 'Ocultar o meu endereço nas chamadas';

  @override
  String get callsHideAddressSubtitle => 'Através do nosso servidor: a outra pessoa não verá o seu endereço IP, mas o atraso pode aumentar';

  @override
  String get desktopJoinRoomByLink => 'Entrar por link';

  @override
  String get desktopJoinRoomLinkHint => 'Cole o link do convite';

  @override
  String get desktopJoinRoomLinkInvalid => 'Este não é um link de convite para uma sala';

  @override
  String get desktopRoomLimitTitle => 'Limite de salas atingido';

  @override
  String desktopRoomLimitCreate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pode criar no máximo $count salas.',
      one: 'Pode criar no máximo $count sala.',
    );
    return '$_temp0';
  }

  @override
  String desktopRoomLimitJoin(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pode estar no máximo em $count salas. Para entrar numa nova, saia primeiro de uma das suas salas.',
      one: 'Pode estar no máximo em $count sala. Para entrar numa nova, saia primeiro de uma das suas salas.',
    );
    return '$_temp0';
  }

  @override
  String get desktopRoomLimitPremium => 'Com o Premium, este limite é maior — a subscrição gere-se na app do telemóvel.';

  @override
  String get desktopOfflineLockTitle => 'Pedir a palavra-passe após muito tempo sem ligação';

  @override
  String get desktopOfflineLockDescription => 'Se este computador não contactar o servidor durante mais tempo do que o indicado, pede a palavra-passe ao arrancar. Um computador perdido nunca recebe o encerramento remoto, mas atinge este limite.';

  @override
  String get desktopOfflineLockNever => 'Nunca';

  @override
  String get desktopOfflineLockDays7 => '7 dias';

  @override
  String get desktopOfflineLockDays14 => '14 dias';

  @override
  String get desktopOfflineLockDays30 => '30 dias';

  @override
  String get desktopPollTitle => 'Sondagem';

  @override
  String get desktopPollAnonymous => 'Sondagem anónima';

  @override
  String get desktopPollClosed => 'Encerrada';

  @override
  String desktopPollVoters(Object count) {
    return 'Votaram: $count';
  }

  @override
  String get desktopPollMultipleHint => 'Podes escolher várias';

  @override
  String get desktopPollCloseAction => 'Encerrar a sondagem';

  @override
  String get desktopEventTitle => 'Evento';

  @override
  String get desktopEventGoing => 'Vou';

  @override
  String get desktopEventMaybe => 'Talvez';

  @override
  String get desktopEventNo => 'Não vou';

  @override
  String get desktopPollNewTitle => 'Nova sondagem';

  @override
  String get desktopPollQuestionHint => 'Pergunta';

  @override
  String desktopPollOptionHint(Object index) {
    return 'Opção $index';
  }

  @override
  String get desktopPollAddOption => 'Adicionar opção';

  @override
  String get desktopPollCreateAction => 'Criar';

  @override
  String get desktopPollNeedTwo => 'É precisa uma pergunta e pelo menos duas opções';

  @override
  String get desktopPollMultipleLabel => 'Várias respostas';

  @override
  String get desktopPollAnonymousLabel => 'Anónima';

  @override
  String get desktopEventNewTitle => 'Novo evento';

  @override
  String get desktopEventTitleHint => 'Título';

  @override
  String get desktopEventDescriptionHint => 'Descrição';

  @override
  String get desktopEventLocationHint => 'Local';

  @override
  String get desktopEventPickWhen => 'Escolher data e hora';

  @override
  String get desktopEventNeedTitleAndDate => 'São precisos um título e uma data';

  @override
  String get desktopViewerOpenExternally => 'Abrir noutra aplicação';

  @override
  String get desktopViewerSaveAs => 'Guardar como…';

  @override
  String desktopViewerPage(Object page, Object total) {
    return 'Página $page de $total';
  }

  @override
  String get desktopViewerFailed => 'Não foi possível mostrar o ficheiro';

  @override
  String get desktopViewerPageFailed => 'Não foi possível mostrar esta página';

  @override
  String get desktopViewerTooLarge => 'O ficheiro é grande demais para mostrar aqui';

  @override
  String get desktopSupportAttach => 'Anexar um ficheiro';

  @override
  String desktopSupportAttachHint(Object limit) {
    return 'Uma captura de ecrã ou um ficheiro de registo — até $limit. O anexo é cifrado juntamente com a mensagem.';
  }

  @override
  String desktopSupportTooLarge(Object limit) {
    return 'O ficheiro é maior do que $limit e não pode ser enviado';
  }

  @override
  String get desktopSupportUnreadable => 'Não foi possível ler o ficheiro';

  @override
  String get desktopSupportRemoveAttachment => 'Remover o anexo';

  @override
  String desktopSupportMegabytes(Object value) {
    return '$value MB';
  }

  @override
  String get desktopSupportYou => 'Você';

  @override
  String get desktopSupportShrunk => 'A imagem foi reduzida para caber';

  @override
  String get desktopStickerPackTitle => 'Pacote de autocolantes';

  @override
  String get desktopStickerPackAddPlain => 'Adicionar o pacote';

  @override
  String get desktopStickerPackInstalled => 'Instalado';

  @override
  String get desktopStickerPackInstalling => 'A instalar…';

  @override
  String get desktopStickerPackOwn => 'Este é o seu próprio pacote';

  @override
  String get desktopStickerPackNoAuthor => 'O autor do pacote é desconhecido — abra o mesmo autocolante numa conversa individual';

  @override
  String desktopStickerPackInstallingProgress(Object done, Object total) {
    return 'A instalar… $done/$total';
  }

  @override
  String desktopStickerPackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count autocolantes',
      one: '$count autocolante',
    );
    return '$_temp0';
  }

  @override
  String desktopStickerPackAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adicionar $count autocolantes',
      one: 'Adicionar $count autocolante',
    );
    return '$_temp0';
  }

  @override
  String get desktopPairingTitle => 'Ligue o Secretly Desktop';

  @override
  String desktopPairingHowTo(String settings, String devices, String button) {
    return 'No telemóvel abra Secretly → $settings → $devices → «$button» e leia este código QR.';
  }

  @override
  String get desktopPairingPreparingQr => 'A preparar o QR…';

  @override
  String get desktopPairingQrUnavailable => 'QR indisponível';

  @override
  String get desktopPairingCodeExpired => 'O código expirou — a atualizar…';

  @override
  String desktopPairingCodeValidFor(Object time) {
    return 'O código é válido por mais $time';
  }

  @override
  String get desktopPairingPrepareFailed => 'Não foi possível preparar o código. Verifique a sua ligação à internet e tente novamente.';

  @override
  String get desktopPairingRevoked => 'Este dispositivo foi removido da conta, por isso não é criado nenhum código.\nLigue o computador de novo — receberá uma nova identidade de dispositivo e a antiga continua revogada. Só uma confirmação a partir do telemóvel dá acesso às conversas.';

  @override
  String get desktopPairingPreparingNew => 'A preparar uma nova ligação…';

  @override
  String get desktopPairingConnectAsNew => 'Ligar como novo dispositivo';

  @override
  String get desktopPairingIdentityResetFailed => 'Não foi possível recriar a identidade do dispositivo. Reinicie a aplicação e tente novamente.';

  @override
  String get desktopPairingWaitingConfirm => 'A aguardar confirmação…';

  @override
  String get desktopPairingNewQr => 'Gerar um novo QR';

  @override
  String get desktopPairingCreatingRequest => 'A criar o pedido…';

  @override
  String get desktopPairingReadyToScan => 'Pronto para ler';

  @override
  String get desktopPairingWaitingScan => 'A aguardar a leitura no telemóvel…';

  @override
  String get desktopPairingScannedConfirmOnPhone => 'QR lido — confirme no telemóvel.';

  @override
  String get desktopPairingFetchingProfile => 'A obter o perfil e as chaves…';

  @override
  String get desktopPairingConnectedLoading => 'Ligado. A carregar…';

  @override
  String get desktopPairingConnectionError => 'Erro de ligação. Tente novamente.';

  @override
  String get desktopMenuReaction => 'Reação';

  @override
  String get desktopMenuContinueInTopic => 'Continuar num tópico';

  @override
  String get desktopMenuCopySelection => 'Copiar a seleção';

  @override
  String get desktopMenuCopyText => 'Copiar o texto';

  @override
  String get desktopMenuCopyLink => 'Copiar a ligação';

  @override
  String get desktopMenuTranslate => 'Traduzir';

  @override
  String get desktopMenuHideTranslation => 'Ocultar a tradução';

  @override
  String get desktopMenuSelect => 'Selecionar';

  @override
  String get desktopMenuPhotoOrVideo => 'Foto ou vídeo';

  @override
  String get desktopMenuContact => 'Contacto';

  @override
  String get desktopMenuLocation => 'Localização';

  @override
  String get desktopListPinned => 'AFIXADOS';

  @override
  String get desktopListToday => 'HOJE';

  @override
  String get desktopListYesterday => 'ONTEM';

  @override
  String get desktopListThisWeek => 'ESTA SEMANA';

  @override
  String get desktopListEarlier => 'ANTES';

  @override
  String get desktopListNothingFound => 'Nada encontrado';

  @override
  String get desktopListAddFavourite => 'Adicionar aos favoritos';

  @override
  String get desktopListRemoveFavourite => 'Remover dos favoritos';

  @override
  String get desktopListMute => 'Silenciar';

  @override
  String get desktopListMarkRead => 'Marcar como lida';

  @override
  String get desktopListArchive => 'Arquivar';

  @override
  String get desktopListFolders => 'Pastas';

  @override
  String get desktopListCreate => 'Criar';

  @override
  String get desktopListTyping => 'a escrever';

  @override
  String get desktopListDraftPrefix => 'Rascunho: ';

  @override
  String desktopListDiscussion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Conversa · $count participantes',
      one: 'Conversa · $count participante',
    );
    return '$_temp0';
  }

  @override
  String get desktopCallServerSilent => 'O servidor não respondeu. Tente novamente ou saia da chamada.';

  @override
  String get desktopCallRoomMissing => 'A sala não está disponível no servidor — não é possível iniciar uma chamada nela.';

  @override
  String get desktopCallNoServer => 'Sem ligação ao servidor. Verifique a sua ligação.';

  @override
  String get desktopCallJoinFailed => 'Não foi possível entrar na chamada. Verifique a ligação e tente novamente.';

  @override
  String desktopCallSharingScreen(Object name) {
    return '$name está a partilhar o ecrã';
  }

  @override
  String get desktopCallRoomEmpty => 'Ainda não foi escrito nada na sala';

  @override
  String get desktopCallMessageHint => 'Mensagem para a sala…';

  @override
  String get desktopCallSendToRoom => 'Enviar para a sala';

  @override
  String desktopCallParticipantsTab(Object count) {
    return 'Participantes · $count';
  }

  @override
  String get desktopCallNotesTab => 'Notas';

  @override
  String get desktopCallLinkCopied => 'Ligação copiada';

  @override
  String get desktopCallFailed => 'Não foi possível';

  @override
  String desktopCallFailedWith(Object error) {
    return 'Não foi possível: $error';
  }

  @override
  String get desktopCallMicOn => 'Ligar o microfone';

  @override
  String get desktopCallMicOff => 'Desligar o microfone';

  @override
  String get desktopCallCamOn => 'Ligar a câmara';

  @override
  String get desktopCallCamOff => 'Desligar a câmara';

  @override
  String get desktopCallNoMediaVideo => 'O servidor não forneceu canal de media — o vídeo está indisponível';

  @override
  String get desktopCallLayoutSingle => 'Um';

  @override
  String get desktopCallLayoutGrid => 'Grelha';

  @override
  String get desktopCallShowOneLarge => 'Mostrar uma pessoa em grande';

  @override
  String get desktopCallShowGrid => 'Mostrar todos em grelha';

  @override
  String get desktopCallScreen => 'Ecrã';

  @override
  String get desktopCallShareStop => 'Parar a partilha do ecrã';

  @override
  String get desktopCallShareStart => 'Partilhar o ecrã';

  @override
  String get desktopCallNoMediaScreen => 'O servidor não forneceu canal de media — a partilha de ecrã está indisponível';

  @override
  String get desktopCallLeave => 'Sair';

  @override
  String get desktopCallLeaveCall => 'Sair da chamada';

  @override
  String get desktopCallNoMediaBoth => 'O servidor não forneceu canal de media: esta chamada não terá som nem vídeo';

  @override
  String get desktopCallDiscussion => 'Conversa';

  @override
  String desktopCallDiscussionOf(Object title) {
    return 'Conversa · $title';
  }

  @override
  String get desktopCallEncrypted => 'A chamada é cifrada de ponta a ponta';

  @override
  String get desktopRoomCallTransportEncrypted => 'Cifrada em trânsito até ao nosso servidor de multimédia — ainda não de ponta a ponta';

  @override
  String desktopCallDurationOnAir(Object duration, Object count) {
    return '$duration · $count no ar';
  }

  @override
  String get desktopCallExitFullScreen => 'Sair do ecrã inteiro';

  @override
  String get desktopCallFullScreen => 'Ecrã inteiro';

  @override
  String get desktopCallDemoRoom => 'Sala de demonstração';

  @override
  String get desktopCallNoCallYet => 'Ainda não há chamada';

  @override
  String get desktopCallDemoExplain => 'Existe apenas neste computador e não está no servidor — não é possível iniciar uma chamada. Numa sala real o botão funciona.';

  @override
  String get desktopCallStartHint => 'Comece — os outros verão o convite na sala';

  @override
  String get desktopCallVoiceOnly => 'Só voz';

  @override
  String get desktopCallWithCamera => 'Com câmara';

  @override
  String get desktopCallConnecting => 'A ligar…';

  @override
  String get desktopCallOngoing => 'Está a decorrer uma conversa';

  @override
  String desktopCallOnAir(Object count) {
    return '$count no ar';
  }

  @override
  String get desktopCallJoin => 'Juntar-se';

  @override
  String get desktopCallFullScreenShort => 'Ecrã inteiro';

  @override
  String get desktopCallReconnecting => 'a religar';

  @override
  String get desktopCallCannotHear => 'não ouve';

  @override
  String get desktopCallSharingShort => 'está a partilhar o ecrã';

  @override
  String get desktopCallCameraOn => 'câmara ligada';

  @override
  String get desktopCallPickDevice => 'Escolher um dispositivo';

  @override
  String get desktopCallPreparingLink => 'A preparar a ligação…';

  @override
  String get desktopCallInvite => 'Convidar';

  @override
  String desktopCallFps(Object fps) {
    return '$fps f/s';
  }

  @override
  String get desktopSettingsTitle => 'Definições';

  @override
  String get desktopSettingsGroupApp => 'Aplicação';

  @override
  String get desktopSettingsGroupPrivacy => 'Privacidade e segurança';

  @override
  String get desktopSettingsGroupAccount => 'Conta e dados';

  @override
  String get desktopSettingsGeneralLabel => 'Geral';

  @override
  String get desktopSettingsGeneralSubtitle => 'Idioma, comportamento da aplicação';

  @override
  String get desktopSettingsGeneralKeywords => 'idioma, região, enter, envio, entrada';

  @override
  String get desktopSettingsAppearanceLabel => 'Aspeto';

  @override
  String get desktopSettingsAppearanceSubtitle => 'Tema, acento, fundo da conversa';

  @override
  String get desktopSettingsAppearanceKeywords => 'tema, acento, fundo, balões, cor, escuro, marcas, animação';

  @override
  String get desktopSettingsShortcutsLabel => 'Atalhos de teclado';

  @override
  String get desktopSettingsShortcutsSubtitle => 'O que premir para ser mais rápido';

  @override
  String get desktopSettingsShortcutsKeywords => 'teclas, atalhos, rápido, cmd, ctrl';

  @override
  String get desktopSettingsPowerLabel => 'Consumo de energia';

  @override
  String get desktopSettingsPowerSubtitle => 'O que gasta a bateria';

  @override
  String get desktopSettingsPowerKeywords => 'bateria, animação, molduras, vidro, desempenho, calor';

  @override
  String get desktopSettingsNotificationsLabel => 'Notificações';

  @override
  String get desktopSettingsNotificationsSubtitle => 'Sons, pré-visualização, silêncio';

  @override
  String get desktopSettingsNotificationsKeywords => 'som, pré-visualização, silêncio, não incomodar, faixa, texto';

  @override
  String get desktopSettingsCallsLabel => 'Chamadas';

  @override
  String get desktopSettingsCallsSubtitle => 'Receber chamadas e partilhar o ecrã';

  @override
  String get desktopSettingsCallsKeywords => 'chamadas, recebidas, partilha de ecrã, vídeo, áudio';

  @override
  String get desktopSettingsMediaLabel => 'Som e vídeo';

  @override
  String get desktopSettingsMediaSubtitle => 'Câmara e microfone para chamadas';

  @override
  String get desktopSettingsMediaKeywords => 'câmara, microfone, dispositivo, webcam, auscultadores, som, vídeo';

  @override
  String get desktopSettingsPrivacyLabel => 'Privacidade';

  @override
  String get desktopSettingsPrivacySubtitle => 'Quem vê o quê sobre si';

  @override
  String get desktopSettingsPrivacyKeywords => 'quem vê, visto por último, foto, chamadas, mensagens, reencaminhar, alcunha, procura, desconhecidos';

  @override
  String get desktopSettingsSecurityLabel => 'Segurança';

  @override
  String get desktopSettingsSecuritySubtitle => 'Cifra e dispositivos verificados';

  @override
  String get desktopSettingsSecurityKeywords => 'cifra, e2ee, verificados, bloqueio, palavra-passe, touch id, verificação';

  @override
  String get desktopSettingsBackupLabel => 'Cópia de segurança';

  @override
  String get desktopSettingsBackupSubtitle => 'O que salva o histórico das conversas';

  @override
  String get desktopSettingsBackupKeywords => 'cópia, backup, restauro, safe backup, palavra-passe, media';

  @override
  String get desktopSettingsBlockedLabel => 'Bloqueados';

  @override
  String get desktopSettingsBlockedSubtitle => 'A quem está vedado o acesso';

  @override
  String get desktopSettingsBlockedKeywords => 'bloqueio, bloqueados, desbloquear, lista negra, spam';

  @override
  String get desktopSettingsDevicesLabel => 'Sessões e dispositivos';

  @override
  String get desktopSettingsDevicesSubtitle => 'Sessões ativas';

  @override
  String get desktopSettingsDevicesKeywords => 'dispositivos, sessões, qr, ligação, terminar sessão, cópia';

  @override
  String get desktopSettingsAccountLabel => 'Conta';

  @override
  String get desktopSettingsAccountSubtitle => 'Perfil e terminar sessão';

  @override
  String get desktopSettingsAccountKeywords => 'nome, sobre mim, id, terminar sessão, repor';

  @override
  String get desktopSettingsStorageLabel => 'Armazenamento';

  @override
  String get desktopSettingsStorageSubtitle => 'Cache, transferências';

  @override
  String get desktopSettingsStorageKeywords => 'cache, espaço, limpar, media, transferências';

  @override
  String get desktopSettingsSupportLabel => 'Apoio';

  @override
  String get desktopSettingsSupportSubtitle => 'Uma conversa cifrada connosco';

  @override
  String get desktopSettingsSupportKeywords => 'apoio, ajuda, problema, erro, escrever';

  @override
  String get desktopSettingsAboutLabel => 'Acerca';

  @override
  String get desktopSettingsAboutKeywords => 'versão, compilação, licenças, site';

  @override
  String get desktopSettingsDangerLabel => 'Eliminar a conta';

  @override
  String get desktopSettingsEndCallFirst => 'Termine primeiro a chamada ativa.';

  @override
  String get desktopSettingsSignOutTitle => 'Terminar sessão neste computador?';

  @override
  String get desktopSettingsSignOutBody => 'Deste computador serão removidas as conversas, as chaves e a cache. A conta e o histórico no telemóvel não são afetados — o computador pode ser ligado de novo por código QR.';

  @override
  String get desktopSettingsSignOut => 'Terminar sessão';

  @override
  String desktopSettingsSignOutFailed(Object error) {
    return 'Não foi possível terminar a sessão: $error';
  }

  @override
  String get desktopSettingsActive => 'ativo';

  @override
  String get desktopGeneralSystemLanguage => 'Do sistema';

  @override
  String get desktopGeneralInterfaceLanguage => 'Idioma da interface';

  @override
  String get desktopGeneralAppliesAtOnce => 'Aplica-se de imediato';

  @override
  String get desktopGeneralBehaviour => 'Comportamento';

  @override
  String get desktopGeneralEnterSends => 'Enter envia a mensagem';

  @override
  String get desktopGeneralShiftEnterNewline => 'Shift+Enter inicia uma nova linha';

  @override
  String get desktopGeneralEnterNewline => 'Enter inicia uma nova linha, Shift+Enter envia';

  @override
  String get desktopGeneralHoverMenu => 'Menu ao passar sobre uma mensagem';

  @override
  String get desktopGeneralHoverMenuOn => 'Acima da mensagem aparecem reações e ações';

  @override
  String get desktopGeneralHoverMenuOff => 'As ações estão no botão direito';

  @override
  String get desktopGeneralLinkPreviews => 'Pré-visualização de ligações';

  @override
  String get desktopGeneralLinkPreviewsOn => 'O cartão da ligação segue com a mensagem';

  @override
  String get desktopGeneralLinkPreviewsOff => 'As ligações seguem sem cartão e nenhuma página é aberta';

  @override
  String get desktopGeneralDoubleClickReply => 'Duplo clique para responder';

  @override
  String get desktopGeneralDoubleClickReplyHint => 'Duplo clique numa mensagem para lhe responder. No texto, seleciona uma palavra';

  @override
  String get desktopPowerAnimations => 'Animações';

  @override
  String get desktopPowerAnimationsHint => 'Está tudo ligado por omissão. Desligue de cima para baixo se o portátil aquecer ou a bateria descer.';

  @override
  String get desktopPowerFramesTitle => 'Animação de molduras e estados';

  @override
  String get desktopPowerFramesHint => 'Molduras de avatar animadas e estados com emoji dos outros. A mais pesada das três — desligue primeiro.';

  @override
  String get desktopPowerGlassBubbles => 'Balões de vidro';

  @override
  String get desktopPowerGlassBubblesHint => 'Desfoque por trás das mensagens recebidas';

  @override
  String get desktopPowerMattePanels => 'Painéis mate';

  @override
  String get desktopPowerMattePanelsHint => 'Desfoque em painéis e janelas emergentes';

  @override
  String get desktopPowerNotAffectedTitle => 'O que isto não afeta';

  @override
  String get desktopPowerNotAffectedHint => 'A entrega de mensagens, a cifra e as notificações funcionam da mesma forma com qualquer valor. Estas opções afetam apenas o desenho.';

  @override
  String get desktopNotifHidden => 'Oculto';

  @override
  String get desktopNotifSenderOnly => 'Apenas o remetente';

  @override
  String get desktopNotifSenderAndText => 'Remetente e texto';

  @override
  String get desktopNotifUnavailableHere => 'Não disponível nesta plataforma.';

  @override
  String get desktopNotifShowPreview => 'Mostrar uma pré-visualização da mensagem';

  @override
  String get desktopNotifInSystem => 'Em notificações e janelas pop-up';

  @override
  String get desktopNotifDirectChats => 'Conversas individuais';

  @override
  String get desktopNotifDirectChatsHint => 'Avisos de mensagens individuais';

  @override
  String get desktopNotifRooms => 'Salas';

  @override
  String get desktopNotifRoomsHint => 'Avisos de mensagens nas salas';

  @override
  String get desktopNotifSound => 'Som';

  @override
  String get desktopNotifWhileFocused => 'Com a janela aberta';

  @override
  String get desktopNotifWhileFocusedHint => 'Notificar também mensagens de outras conversas. Nunca da conversa aberta';

  @override
  String get desktopNotifOwnWindows => 'Notificações como no Telegram';

  @override
  String get desktopNotifOwnWindowsHint => 'Janelinhas próprias no canto do ecrã: não roubam o foco e esperam enquanto o rato está por cima. Desligado — notificações do sistema Windows.';

  @override
  String get desktopNotifDnd => 'Não incomodar';

  @override
  String get desktopNotifDndHint => 'Desligar todas as notificações';

  @override
  String get desktopWallpaperNavy => 'Azul-noite';

  @override
  String get desktopWallpaperGraphite => 'Grafite';

  @override
  String get desktopWallpaperTeal => 'Turquesa';

  @override
  String get desktopWallpaperPlum => 'Ameixa';

  @override
  String get desktopWallpaperWine => 'Vinho';

  @override
  String get desktopWallpaperMint => 'Menta';

  @override
  String get desktopWallpaperLavender => 'Lavanda';

  @override
  String get desktopWallpaperSunset => 'Pôr do sol';

  @override
  String get desktopWallpaperPeach => 'Pêssego';

  @override
  String get desktopWallpaperSky => 'Céu';

  @override
  String get desktopWallpaperMidnight => 'Meia-noite';

  @override
  String get desktopAppearanceHint => 'O esquema desta janela. O telemóvel tem o seu — esta definição não viaja para lado nenhum.';

  @override
  String get desktopAppearanceScheme => 'Esquema';

  @override
  String get desktopAppearanceDark => 'Escuro';

  @override
  String get desktopAppearanceLight => 'Claro';

  @override
  String get desktopAppearanceAccent => 'Acento da interface';

  @override
  String get desktopAppearanceAccentHint => 'Botões, os seus balões e as seleções em toda a aplicação.';

  @override
  String get desktopAppearanceWallpaper => 'Fundo da conversa';

  @override
  String get desktopAppearanceWallPulse => 'O fundo acompanha a mensagem';

  @override
  String get desktopAppearanceWallPulseHint => 'Uma onda de luz percorre o padrão: para cima ao enviar, para baixo ao receber.';

  @override
  String get desktopAppearanceBubbleStyle => 'Estilo dos balões';

  @override
  String get desktopAppearanceBubbleStyleHint => 'A cor das suas mensagens enviadas em todas as conversas.';

  @override
  String get desktopAppearanceSenderColour => 'Cor do nome do remetente';

  @override
  String get desktopAppearanceSenderColourHint => 'A cor da alcunha da outra pessoa nas conversas de grupo.';

  @override
  String get desktopAppearanceIndicatorColour => 'Cor dos indicadores';

  @override
  String get desktopAppearanceTabTheme => 'Tema e texto';

  @override
  String get desktopAppearanceTabWallpaper => 'Fundo da conversa';

  @override
  String get desktopAppearanceTabMessages => 'Mensagens';

  @override
  String get desktopAppearanceReset => 'Predefinição';

  @override
  String get desktopAppearanceResetDone => 'O aspeto voltou à predefinição';

  @override
  String get desktopAppearanceResetUndo => 'Anular';

  @override
  String get desktopAppearanceAutosave => 'Guardado automaticamente';

  @override
  String get desktopAppearancePremiumOnly => 'Isto faz parte do Premium — a subscrição gere-se na app do telemóvel';

  @override
  String get desktopAppearancePresets => 'Conjuntos prontos';

  @override
  String get desktopAppearancePresetsHint => 'Acento, fundo, balões e indicadores num clique';

  @override
  String get desktopAppearancePresetClassic => 'Clássico';

  @override
  String get desktopAppearancePresetOcean => 'Oceano';

  @override
  String get desktopAppearancePresetSunset => 'Pôr do sol';

  @override
  String get desktopAppearancePresetForest => 'Floresta';

  @override
  String get desktopAppearancePresetNight => 'Noite';

  @override
  String get desktopAppearanceSystem => 'Sistema';

  @override
  String get desktopAppearanceDensity => 'Densidade das mensagens';

  @override
  String get desktopAppearanceDensityCozy => 'Confortável';

  @override
  String get desktopAppearanceDensityCompact => 'Compacta';

  @override
  String get desktopAppearanceWallpaperAllChats => 'Fundo de todas as conversas. Os animados brilham suavemente';

  @override
  String get desktopAppearanceStatic => 'Estáticos';

  @override
  String get desktopAppearanceLive => 'Animados';

  @override
  String get desktopAppearanceLiveBadge => 'LIVE';

  @override
  String get desktopAppearanceDim => 'Escurecer';

  @override
  String get desktopAppearanceAnimPattern => 'Animação do padrão';

  @override
  String get desktopAppearanceLiveOnlyBadge => 'só fundos animados';

  @override
  String get desktopWallAnimShortContinuous => 'Sempre';

  @override
  String get desktopWallAnimShortOnEnter => 'Ao abrir';

  @override
  String get desktopWallAnimShortTap => 'Ao clicar';

  @override
  String get desktopWallAnimShortOff => 'Desligada';

  @override
  String desktopAppearanceGoLive(Object link) {
    return 'Escolha $link para configurar a animação.';
  }

  @override
  String get desktopAppearanceGoLiveLink => 'fundos animados';

  @override
  String get desktopAppearanceShape => 'Forma';

  @override
  String get desktopAppearanceShapeSharp => 'Retas';

  @override
  String get desktopAppearanceShapeMedium => 'Médias';

  @override
  String get desktopAppearanceShapeRound => 'Redondas';

  @override
  String get desktopAppearanceNamesMulti => 'Multicolores';

  @override
  String get desktopAppearanceIndicatorHint => 'Vistos de leitura na lista de conversas, ligações e seleção de texto';

  @override
  String get desktopAppearanceSummaryPrefix => 'Agora:';

  @override
  String get desktopAppearanceSummaryDark => 'esquema escuro';

  @override
  String get desktopAppearanceSummaryLight => 'esquema claro';

  @override
  String get desktopAppearanceSummarySystem => 'esquema do sistema';

  @override
  String desktopAppearanceSummaryBubbles(Object name) {
    return 'balões «$name»';
  }

  @override
  String desktopAppearanceSummaryText(Object size) {
    return 'texto $size';
  }

  @override
  String get desktopAppearancePreview => 'Pré-visualização';

  @override
  String get desktopAppearancePreviewReplay => 'Reabrir';

  @override
  String get desktopAppearancePreviewReplayHint => 'Reabrir a conversa para ver a animação';

  @override
  String get desktopAppearancePreviewIncoming => 'Recebida';

  @override
  String get desktopAppearancePreviewIncomingHint => 'Receber uma mensagem';

  @override
  String get desktopAppearancePreviewChat => 'Equipa de design';

  @override
  String get desktopAppearancePreviewMembers => '5 membros, 3 online';

  @override
  String desktopAppearancePreviewTyping(Object name) {
    return '$name está a escrever…';
  }

  @override
  String get desktopAppearancePreviewAnna => 'Ana';

  @override
  String get desktopAppearancePreviewMax => 'Max';

  @override
  String get desktopAppearancePreviewLiza => 'Lisa';

  @override
  String get desktopAppearancePreviewMsg1 => 'Mudei o fundo da nossa conversa — vejam';

  @override
  String get desktopAppearancePreviewMsg2 => 'Os animados são ótimos. Sobretudo a onda quando escreves';

  @override
  String get desktopAppearancePreviewMsg3 => 'Vou experimentar os mesmos';

  @override
  String get desktopAppearancePreviewMsg4 => 'Também dá para mudar o tamanho do texto?';

  @override
  String get desktopAppearancePreviewMsg5 => 'Sim, em «Aspeto». Mais em www.secretlyapp.com';

  @override
  String get desktopAppearancePreviewOwnDefault => 'A testar como ficam as novas definições';

  @override
  String get desktopAppearancePreviewReply1 => 'Está ótimo!';

  @override
  String get desktopAppearancePreviewReply2 => 'Oh, assim está muito melhor';

  @override
  String get desktopAppearancePreviewReply3 => 'Depois diz-me que fundo escolheste';

  @override
  String get desktopAppearancePreviewReply4 => 'Essa cor dos balões fica-te bem';

  @override
  String get desktopAppearancePreviewReply5 => 'Vou pôr os mesmos';

  @override
  String get desktopBackupEvery6h => 'A cada 6 horas';

  @override
  String get desktopBackupEvery12h => 'A cada 12 horas';

  @override
  String get desktopBackupDaily => 'Uma vez por dia';

  @override
  String get desktopBackupWeekly => 'Uma vez por semana';

  @override
  String get desktopBackupOffWarning => 'A cópia automática está desligada — não haverá nada para restaurar o histórico';

  @override
  String get desktopBackupNeverRan => 'Ligada, mas ainda nunca foi executada';

  @override
  String desktopBackupLastFailedWith(Object error) {
    return 'A última cópia falhou: $error';
  }

  @override
  String get desktopBackupLastFailed => 'A última cópia falhou';

  @override
  String get desktopBackupStale => 'A cópia há muito que não é atualizada';

  @override
  String get desktopBackupFresh => 'A cópia está atualizada';

  @override
  String get desktopBackupState => 'Estado';

  @override
  String get desktopBackupAutomatic => 'Cópia automática';

  @override
  String get desktopBackupAutomaticHint => 'A cópia está cifrada com a sua palavra-passe. Sem ela, nem nós nem ninguém a consegue restaurar — por isso é preciso lembrá-la.';

  @override
  String get desktopBackupCreateAuto => 'Criar automaticamente';

  @override
  String get desktopBackupUploadServer => 'Carregar para o servidor';

  @override
  String get desktopBackupUploadServerHint => 'Disponível a partir de qualquer dispositivo';

  @override
  String get desktopBackupKeepLocal => 'Guardar neste computador';

  @override
  String get desktopBackupKeepLocalHint => 'Não depende da rede';

  @override
  String get desktopBackupIncludeMedia => 'Incluir a media';

  @override
  String get desktopBackupIncludeMediaHint => 'A cópia ficará bastante maior';

  @override
  String get desktopBackupFrequency => 'Frequência';

  @override
  String get desktopBackupNowhereTitle => 'A cópia não é guardada em lado nenhum';

  @override
  String get desktopBackupNowhereHint => 'A cópia automática está ligada mas ambos os destinos estão desligados — ou seja, não é criada nenhuma cópia. Ligue o servidor ou este computador.';

  @override
  String get desktopBackupRecoveryKey => 'Kit de recuperação';

  @override
  String get desktopBackupCreateRecoveryKey => 'Criar um kit de recuperação';

  @override
  String get desktopBackupRecoveryKeyHint => 'Vai precisar dele se não restar nenhum dispositivo com o Secretly. Guarde-o separado da palavra-passe.';

  @override
  String desktopBackupKeyFailed(Object error) {
    return 'Não foi possível criar a chave: $error';
  }

  @override
  String get desktopBackupKeyPassword => 'Palavra-passe do kit de recuperação';

  @override
  String get desktopBackupPasswordsDiffer => 'As palavras-passe não coincidem.';

  @override
  String get desktopBackupKeyPasswordHint => 'Esta palavra-passe cifra o próprio kit. Não substitui a palavra-passe da aplicação e não é guardada em lado nenhum — não pode ser recuperada.';

  @override
  String get desktopBackupPasswordAgain => 'Outra vez';

  @override
  String desktopUnblockTitle(Object name) {
    return 'Desbloquear $name?';
  }

  @override
  String get desktopUnblockBody => 'Esta pessoa poderá voltar a escrever-lhe e a ligar-lhe.';

  @override
  String get desktopUnblockAction => 'Desbloquear';

  @override
  String get desktopPrivacyLastSeen => 'Visto por último';

  @override
  String get desktopPrivacyProfilePhoto => 'Fotos de perfil';

  @override
  String get desktopPrivacyForwarding => 'Reencaminhamento de mensagens';

  @override
  String get desktopPrivacyCalls => 'Chamadas';

  @override
  String get desktopPrivacyVoice => 'Mensagens de voz';

  @override
  String get desktopPrivacyMessages => 'Mensagens';

  @override
  String get desktopPrivacyNobody => 'Ninguém';

  @override
  String get desktopPrivacyEverybody => 'Todos';

  @override
  String get desktopPrivacyContacts => 'Contactos';

  @override
  String get desktopPrivacyEncryption => 'Cifra';

  @override
  String get desktopPrivacyEncryptionHint => 'As mensagens, os ficheiros e as chamadas individuais são cifrados de ponta a ponta; as chaves estão apenas nos seus dispositivos. A cifragem ponta a ponta das chamadas de grupo está a ser ativada gradualmente: um cadeado na chamada indica que está ativa; sem ele, a chamada é cifrada apenas em trânsito.';

  @override
  String get desktopPrivacyE2eeActive => 'A cifra de ponta a ponta está ativa';

  @override
  String get desktopPrivacyWhoSees => 'Quem vê';

  @override
  String get desktopPrivacyWhoSeesHint => 'As mesmas definições de visibilidade do seu telemóvel. «Contactos» é aplicado pela aplicação; o servidor só garante «Ninguém».';

  @override
  String get desktopPrivacyVisibility => 'Visibilidade';

  @override
  String get desktopPrivacyByNickname => 'Visível pela alcunha';

  @override
  String get desktopPrivacyByNicknameHint => 'Permitir que o encontrem pela alcunha';

  @override
  String get desktopPrivacySuggest => 'Sugerir pessoas na procura';

  @override
  String get desktopPrivacyStrangers => 'Conversas novas de desconhecidos';

  @override
  String get desktopPrivacyStrangersHint => 'Para o arquivo e sem notificações';

  @override
  String get desktopPrivacyAutoDelete => 'Eliminar a minha conta';

  @override
  String get desktopPrivacyAutoDeleteHint => 'Se não iniciar sessão durante mais tempo do que o prazo escolhido, a conta, as chaves, a cópia no servidor e as filas de mensagens são eliminadas dos nossos servidores. A contagem reinicia a cada início de sessão.';

  @override
  String get desktopPrivacyIfAbsent => 'Se não iniciar sessão';

  @override
  String get desktopPrivacyIn1Month => 'Ao fim de 1 mês';

  @override
  String get desktopPrivacyIn3Months => 'Ao fim de 3 meses';

  @override
  String get desktopPrivacyIn6Months => 'Ao fim de 6 meses';

  @override
  String get desktopPrivacyIn1Year => 'Ao fim de um ano';

  @override
  String get desktopPrivacyIn2Years => 'Ao fim de 2 anos';

  @override
  String get desktopLockImmediately => 'Assim que o foco é perdido';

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
  String get desktopLockNoIdentityService => 'O serviço de verificação de identidade está indisponível — o bloqueio não foi ligado.';

  @override
  String get desktopLockNotConfirmed => 'O bloqueio não foi ligado: a confirmação não passou.';

  @override
  String get desktopLockTitle => 'Bloqueio da aplicação';

  @override
  String get desktopLockTouchIdHint => 'Pedir Touch ID para voltar a entrar depois de perder o foco.';

  @override
  String get desktopLockPasswordHint => 'Pedir a palavra-passe do dispositivo para voltar a entrar depois de perder o foco.';

  @override
  String get desktopLockEnableTouchId => 'Ligar o Touch ID';

  @override
  String get desktopLockEnableLock => 'Ligar o bloqueio';

  @override
  String get desktopLockDevicePassword => 'Palavra-passe do dispositivo';

  @override
  String get desktopLockAfter => 'Bloquear ao fim de';

  @override
  String get desktopLockNow => 'Bloquear agora';

  @override
  String get desktopDevicesEndSessionTitle => 'Terminar a sessão?';

  @override
  String desktopDevicesEndSessionBody(Object id) {
    return 'O dispositivo $id será desligado do seu perfil. Para recuperar o acesso é preciso ler o QR outra vez. Continuar?';
  }

  @override
  String get desktopDevicesEnd => 'Terminar';

  @override
  String desktopDevicesEndFailed(Object error) {
    return 'Não foi possível terminar a sessão: $error';
  }

  @override
  String get desktopDevicesEnded => 'A sessão do dispositivo terminou.';

  @override
  String get desktopDevicesActiveSessions => 'Sessões ativas';

  @override
  String get desktopDevicesDemoHint => 'Modo de demonstração · os dispositivos reais aparecem depois de ligar um perfil';

  @override
  String get desktopDevicesThisComputer => 'macOS · Este computador';

  @override
  String get desktopDevicesDemoMac => 'MacBook Pro · Ativo agora';

  @override
  String get desktopDevicesDemoIphone => 'iOS 18.2 · há 2 horas (demo)';

  @override
  String get desktopDevicesDemoIpad => 'iPadOS 18 · ontem (demo)';

  @override
  String get desktopDevicesThisDevice => 'Este dispositivo';

  @override
  String get desktopDevicesRemoteDevice => 'Dispositivo remoto';

  @override
  String get desktopDevicesDisconnect => 'Desligar';

  @override
  String get desktopDevicesTitle => 'Dispositivos';

  @override
  String desktopDevicesTitleCount(Object count) {
    return 'Dispositivos · $count';
  }

  @override
  String get desktopDevicesHint => 'Os dispositivos associados a este perfil no servidor de chaves.';

  @override
  String get desktopDevicesLoadFailed => 'Não foi possível carregar';

  @override
  String get desktopDevicesRetry => 'Tentar de novo';

  @override
  String get desktopDevicesNone => 'Não foram encontrados dispositivos';

  @override
  String get desktopDevicesNotLinked => 'O perfil ainda não está associado ao servidor.';

  @override
  String get desktopDevicesRefresh => 'Atualizar a lista';

  @override
  String get desktopAccentCustom => 'Cor própria';

  @override
  String get desktopPairTitle => 'Ligar um dispositivo';

  @override
  String get desktopPairHint => 'Mostre o código QR no dispositivo novo ou leia-o a partir do telemóvel';

  @override
  String get desktopPairRequestFailed => 'Não foi possível criar o pedido de ligação';

  @override
  String get desktopPairCodeCopied => 'O conteúdo do QR foi copiado';

  @override
  String get desktopPairNewTitle => 'Ligar um novo dispositivo';

  @override
  String get desktopPairNewHint => 'No dispositivo novo abra o Secretly e escolha «Ligar por QR». Depois leia o código abaixo.';

  @override
  String get desktopPairClose => 'Fechar';

  @override
  String get desktopPairCopyCode => 'Copiar o código';

  @override
  String get desktopPairRefreshQr => 'Atualizar o QR';

  @override
  String desktopSyncPulled(Object count) {
    return 'Novos eventos obtidos: $count';
  }

  @override
  String get desktopSyncTooOften => 'Pedidos a mais — tente mais tarde';

  @override
  String get desktopSyncNothingNew => 'Concluído · não há eventos novos';

  @override
  String get desktopSyncDemoUnavailable => 'Não disponível no modo de demonstração';

  @override
  String desktopSyncBlobsPulled(Object blobs, Object convos) {
    return 'Anexos obtidos: $blobs (conversas: $convos)';
  }

  @override
  String desktopSyncNoBlobs(Object convos) {
    return 'Concluído · não há anexos novos (conversas: $convos)';
  }

  @override
  String get desktopSyncTitle => 'Histórico de outros dispositivos';

  @override
  String get desktopSyncHint => 'Pedir ao telemóvel o histórico recente das conversas. Usa-se se o computador esteve offline mais de 7 dias ou acabou de ser ligado por QR.';

  @override
  String get desktopSyncRunning => 'A sincronizar…';

  @override
  String get desktopSyncAskHistory => 'Pedir o histórico';

  @override
  String get desktopSyncAsk => 'Pedir';

  @override
  String get desktopSyncBlobsRunning => 'A transferir anexos…';

  @override
  String get desktopSyncBlobsAction => 'Obter os anexos';

  @override
  String get desktopSyncBlobsHint => 'Transfere a media das conversas recentes quando os ficheiros faltam localmente (após nova ligação ou muito tempo offline).';

  @override
  String get desktopSyncBlobsShort => 'Obter';

  @override
  String desktopServerBackupOk(Object stamp, Object size, Object profile) {
    return 'Cópia no servidor ✓ · $stamp · $size KB · perfil $profile';
  }

  @override
  String get desktopServerBackupPassword => 'Palavra-passe da cópia';

  @override
  String get desktopServerBackupPasswordHint => 'Com esta palavra-passe a cópia é cifrada e restaurada em qualquer dispositivo. Memorize-a — sem ela a cópia é inútil e não pode ser recuperada.';

  @override
  String get desktopServerBackupRepeat => 'Repita a palavra-passe';

  @override
  String get desktopServerBackupCreate => 'Criar a cópia';

  @override
  String get desktopServerBackupTitle => 'Cópia de segurança no servidor';

  @override
  String get desktopServerBackupHint => 'Uma cópia cifrada da conta no servidor do Secretly. Restaura-se em qualquer dispositivo através de «Restaurar do servidor» com o seu Secretly ID e a palavra-passe.';

  @override
  String get desktopServerBackupLoading => 'A carregar…';

  @override
  String get desktopServerBackupCreateOnServer => 'Criar uma cópia no servidor';

  @override
  String get desktopServerBackupUpdate => 'Atualizar a cópia';

  @override
  String desktopFailedWith(Object error) {
    return 'Não foi possível: $error';
  }

  @override
  String get desktopStorageDeleteModelTitle => 'Eliminar o modelo de reconhecimento?';

  @override
  String get desktopStorageDeleteModelBody => 'A transcrição de mensagens de voz deixará de funcionar até o modelo ser transferido de novo.';

  @override
  String get desktopStorageModelDeleted => 'O modelo foi eliminado';

  @override
  String desktopStorageDeleteFailed(Object error) {
    return 'Não foi possível eliminar: $error';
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
  String get desktopStorageUsage => 'Utilização';

  @override
  String get desktopStorageUsageHint => 'Cache e media neste dispositivo';

  @override
  String desktopStorageClearHint(Object size) {
    return 'Serão libertados $size. As mensagens, os ficheiros que enviou e os recentes não são eliminados — não haveria de onde os recuperar.';
  }

  @override
  String get desktopStorageClear => 'Limpar a cache';

  @override
  String get desktopStorageCounting => 'A calcular…';

  @override
  String get desktopStorageSpeechModel => 'Modelo de reconhecimento de fala';

  @override
  String get desktopStorageSpeechModelHint => 'Serve para transcrever mensagens de voz neste computador, sem enviar o áudio para lado nenhum. Uma limpeza normal da cache NÃO o remove — é grande e transfere-se à parte.';

  @override
  String get desktopStorageDeleteModel => 'Eliminar o modelo';

  @override
  String desktopStorageMedia(Object size) {
    return 'Media · $size';
  }

  @override
  String desktopStorageVoice(Object size) {
    return 'Voz · $size';
  }

  @override
  String desktopStorageOther(Object size) {
    return 'Outros · $size';
  }

  @override
  String get desktopStorageFree => 'Livre';

  @override
  String desktopStorageTotal(Object size) {
    return 'Total · $size';
  }

  @override
  String desktopAboutVersion(Object version, Object build) {
    return 'Versão $version · compilação $build';
  }

  @override
  String get desktopAboutTagline => 'Um mensageiro cifrado de ponta a ponta. Sem publicidade. Código-fonte sob AGPL-3.0.';

  @override
  String get desktopAboutLicences => 'Licenças';

  @override
  String get desktopAboutWebsite => 'Site';

  @override
  String get desktopDangerTitle => 'Eliminar a conta de forma irreversível?';

  @override
  String get desktopDangerBody => 'O perfil, as chaves, os dados locais e o histórico de mensagens serão eliminados neste e noutros dispositivos. Não há retorno.';

  @override
  String get desktopDangerDeleting => 'A eliminar a conta…';

  @override
  String desktopDangerFailed(Object error) {
    return 'Não foi possível eliminar a conta: $error';
  }

  @override
  String get desktopDangerSection => 'Eliminação da conta';

  @override
  String get desktopDangerDemo => 'Modo de demonstração · a eliminação não está disponível sem um perfil ligado.';

  @override
  String get desktopDangerEnterId => 'Escreva o seu Secretly ID para confirmar';

  @override
  String desktopDangerEnterIdExact(Object id) {
    return 'Escreva $id para confirmar';
  }

  @override
  String get desktopDangerAction => 'Eliminar a conta';

  @override
  String get desktopDangerIrreversible => 'Esta ação é irreversível. Serão eliminados todos os seus dados, o histórico de mensagens e as chaves. Não há retorno.';

  @override
  String get desktopSecurityE2ee => 'Cifra de ponta a ponta';

  @override
  String get desktopSecurityE2eeHint => 'As mensagens, os ficheiros e as chamadas individuais são cifrados no seu dispositivo e as chaves nunca saem dos seus dispositivos. O servidor não consegue ler o conteúdo, mas vê dados de serviço, como quem escreve a quem e quando. A cifragem ponta a ponta das chamadas de grupo está a ser ativada gradualmente: um cadeado na chamada indica que está ativa; sem ele, a chamada é cifrada apenas em trânsito.';

  @override
  String get desktopSecurityVerifiedDevices => 'Dispositivos verificados';

  @override
  String get desktopSecurityVerifiedHint => 'Enquanto estiver ligado, as mensagens não seguem para os dispositivos não confirmados da outra pessoa. Protege contra substituição, mas uma mensagem pode não chegar até ela confirmar um novo. Só conversas individuais: não se aplica a grupos.';

  @override
  String get desktopSecurityOnlyVerified => 'Apenas dispositivos verificados';

  @override
  String get desktopSecurityBlocked => 'Os dispositivos não verificados são bloqueados';

  @override
  String get desktopSecurityAllDevices => 'As mensagens seguem para todos os dispositivos da outra pessoa';

  @override
  String get desktopSecurityAppEntry => 'Entrada na aplicação';

  @override
  String get desktopSecurityAppEntryHint => 'Uma palavra-passe ao abrir o Secretly e depois de a janela ter estado escondida mais de um minuto. Aplica-se a este computador.';

  @override
  String get desktopSecurityPersonalScopeHint => 'Uma palavra-passe à parte para a categoria «Pessoais». Sem ela, as conversas pessoais ficam abertas a quem tenha acesso a um computador desbloqueado.';

  @override
  String get desktopCallsInApp => 'Chamadas na aplicação';

  @override
  String get desktopCallsInAppHint => 'Desligue para desativar as chamadas por completo';

  @override
  String get desktopCallsAccept => 'Aceitar chamadas recebidas';

  @override
  String get desktopCallsAcceptHint => 'Poderão ligar-lhe';

  @override
  String get desktopCallsDisabledHint => 'Indisponível enquanto as chamadas estiverem desligadas';

  @override
  String get desktopCallsScreenShare => 'Partilha de ecrã';

  @override
  String get desktopCallsScreenShareHint => 'Receber o ecrã de outra pessoa é uma permissão à parte: pode aparecer algo que não esperava ver.';

  @override
  String get desktopCallsAcceptScreenShare => 'Aceitar partilha de ecrã';

  @override
  String get desktopAccountIdCopied => 'O Secretly ID foi copiado';

  @override
  String get desktopAccountIdHint => 'Este identificador é o que partilha para o encontrarem. Não contém número de telefone nem e-mail.';

  @override
  String get desktopAccountCopy => 'Copiar';

  @override
  String get desktopAccountProfile => 'Perfil';

  @override
  String get desktopAccountProfileHint => 'Nome, foto, estado';

  @override
  String get desktopAccountOpenProfile => 'Abrir a página do perfil';

  @override
  String desktopScopePasswordFor(Object name) {
    return 'Palavra-passe para «$name»';
  }

  @override
  String get desktopScopeMin4 => 'Pelo menos 4 caracteres';

  @override
  String get desktopScopeOn => 'A proteção está ligada';

  @override
  String desktopScopeOnFailed(Object error) {
    return 'Não foi possível ligar: $error';
  }

  @override
  String get desktopScopeOff => 'A proteção está desligada';

  @override
  String desktopScopeOffFailed(Object error) {
    return 'Não foi possível desligar: $error';
  }

  @override
  String get desktopScopePasswordsDiffer => 'As palavras-passe não coincidem';

  @override
  String get desktopScopeTitle => 'Proteção por palavra-passe';

  @override
  String get desktopScopeOnWithPassword => 'Ligada — palavra-passe';

  @override
  String get desktopScopeEnabled => 'Ligada';

  @override
  String get desktopScopeDisabled => 'Desligada';

  @override
  String get desktopScopeChangePassword => 'Mudar a palavra-passe';

  @override
  String get desktopScopeLockNow => 'Bloquear';

  @override
  String desktopBlockedUnblocked(Object name) {
    return '$name foi desbloqueado';
  }

  @override
  String desktopBlockedUnblockFailed(Object error) {
    return 'Não foi possível desbloquear: $error';
  }

  @override
  String get desktopBlockedTitle => 'Bloqueados';

  @override
  String get desktopBlockedEmptyHint => 'A lista está vazia. Bloqueia-se a partir do menu de uma conversa.';

  @override
  String get desktopBlockedHint => 'Estas pessoas não lhe podem escrever nem ligar.';

  @override
  String get desktopBlockedNone => 'Ninguém está bloqueado';

  @override
  String get desktopSupportSent => 'A mensagem foi enviada';

  @override
  String get desktopSupportSendFailed => 'Não foi possível enviar. Verifique a sua ligação.';

  @override
  String get desktopSupportUnavailable => 'O apoio está indisponível';

  @override
  String get desktopSupportUnavailableHint => 'O serviço de apoio está desligado neste momento. Tente mais tarde ou escreva do telemóvel.';

  @override
  String get desktopSupportThread => 'A conversa com o apoio';

  @override
  String get desktopSupportThreadHint => 'As mensagens são cifradas no seu dispositivo. O servidor guarda apenas texto cifrado — só o apoio pode ler a conversa.';

  @override
  String get desktopSupportNoReplies => 'Ainda não há respostas. Descreva o problema — a resposta chega aqui.';

  @override
  String get desktopSupportWrite => 'Escrever ao apoio';

  @override
  String get desktopSupportWriteHint => 'A versão da compilação e o identificador do dispositivo são anexados automaticamente — sem eles o problema é quase impossível de reproduzir.';

  @override
  String get desktopSupportDescribe => 'Descreva o que aconteceu';

  @override
  String get desktopSupportSending => 'A enviar…';

  @override
  String get desktopSupportSend => 'Enviar';

  @override
  String get desktopChatsEmptyHint => 'Comece a conversar no telemóvel — as conversas sincronizam sozinhas para o computador';

  @override
  String get desktopChatsPickOne => 'Escolha uma conversa à esquerda';

  @override
  String desktopChatsSendFailed(Object error) {
    return 'Não foi possível enviar: $error';
  }

  @override
  String desktopChatsSendingTo(Object title) {
    return 'A enviar para «$title»';
  }

  @override
  String get desktopChatsFilterAll => 'Todos';

  @override
  String get desktopChatsFilterUnread => 'Não lidos';

  @override
  String get desktopChatsFilterGroups => 'Grupos';

  @override
  String get desktopChatsFilterArchive => 'Arquivo';

  @override
  String get desktopChatsFilterPersonal => 'Pessoais';

  @override
  String get desktopChatsRenameFolder => 'Mudar o nome da pasta';

  @override
  String get desktopChatsDeleteFolder => 'Eliminar a pasta';

  @override
  String desktopChatsRenameFailed(Object error) {
    return 'Não foi possível mudar o nome: $error';
  }

  @override
  String desktopChatsDeleteFolderTitle(Object name) {
    return 'Eliminar a pasta «$name»?';
  }

  @override
  String get desktopChatsDeleteFolderBody => 'As conversas ficam onde estão — só a pasta é eliminada.';

  @override
  String desktopChatsDeleteFailed(Object error) {
    return 'Não foi possível eliminar: $error';
  }

  @override
  String desktopChatsAddedToFolder(Object name) {
    return 'Adicionado a «$name»';
  }

  @override
  String desktopChatsRemovedFromFolder(Object name) {
    return 'Removido de «$name»';
  }

  @override
  String desktopChatsFolderChangeFailed(Object error) {
    return 'Não foi possível mudar a pasta: $error';
  }

  @override
  String desktopChatsFolderCreated(Object name) {
    return 'A pasta «$name» foi criada';
  }

  @override
  String desktopChatsFolderCreateFailed(Object error) {
    return 'Não foi possível criar a pasta: $error';
  }

  @override
  String get desktopChatsNewFolder => 'Pasta nova';

  @override
  String get desktopChatsFolderName => 'Nome da pasta';

  @override
  String desktopChatsRemoveFromFolder(Object name) {
    return 'Remover de «$name»';
  }

  @override
  String desktopChatsAddToFolder(Object name) {
    return 'Para a pasta «$name»';
  }

  @override
  String get desktopChatsNewFolderWithChat => 'Pasta nova com esta conversa…';

  @override
  String get desktopChatsRemoveFromPersonal => 'Remover de pessoais';

  @override
  String get desktopChatsAddToPersonal => 'Para pessoais';

  @override
  String get desktopChatsArchiveEmpty => 'O arquivo está vazio';

  @override
  String get desktopChatsNoPersonal => 'Não há conversas pessoais';

  @override
  String get desktopChatsPersonalLocked => 'As conversas pessoais estão protegidas por palavra-passe';

  @override
  String get desktopChatsAllRead => 'Tudo lido';

  @override
  String get desktopChatsFolderEmpty => 'Esta pasta ainda está vazia';

  @override
  String get desktopChatsNewChat => 'Conversa nova';

  @override
  String get desktopChatsNewRoom => 'Sala nova';

  @override
  String get desktopChatsStartFailed => 'Não foi possível iniciar a conversa: o perfil está indisponível';

  @override
  String get desktopChatsPhoto => 'Foto';

  @override
  String get desktopChatsVideo => 'Vídeo';

  @override
  String get desktopChatsAudio => 'Áudio';

  @override
  String get desktopChatsVoiceMessage => 'Mensagem de voz';

  @override
  String get desktopChatsVoiceShort => 'Voz';

  @override
  String get desktopChatsLink => 'Ligação';

  @override
  String get desktopChatsSticker => 'Autocolante';

  @override
  String desktopChatsStickerWith(Object label) {
    return 'Autocolante $label';
  }

  @override
  String desktopChatsPoll(Object question) {
    return '📊 Sondagem: $question';
  }

  @override
  String get desktopChatsUnknown => 'desconhecido';

  @override
  String get desktopChatsMember => 'Membro';

  @override
  String get desktopChatsSoundOn => 'Ligar o som';

  @override
  String get desktopChatsSoundOff => 'Sem som';

  @override
  String get desktopMuteMenu => 'Silenciar…';

  @override
  String get desktopMuteFor1h => 'Durante 1 hora';

  @override
  String get desktopMuteFor8h => 'Durante 8 horas';

  @override
  String get desktopMuteFor2d => 'Durante 2 dias';

  @override
  String get desktopMuteForever => 'Até eu voltar a ativar';

  @override
  String get desktopMuteMentionsOnly => 'Apenas menções';

  @override
  String get desktopChatsClearHistoryTitle => 'Limpar o histórico?';

  @override
  String desktopChatsClearHistoryBody(Object title) {
    return 'Todas as mensagens da conversa «$title» serão eliminadas neste dispositivo.';
  }

  @override
  String get desktopChatsClear => 'Limpar';

  @override
  String get desktopChatsHistoryClearedBoth => 'O histórico foi limpo em ambos';

  @override
  String get desktopChatsHistoryCleared => 'O histórico foi limpo';

  @override
  String get desktopChatsDeleteChatTitle => 'Eliminar a conversa?';

  @override
  String desktopChatsDeleteChatBody(Object title) {
    return 'A conversa «$title» será totalmente removida deste dispositivo.';
  }

  @override
  String get desktopRoomDeleteLeaveMenu => 'Eliminar e sair';

  @override
  String desktopRoomDeleteLeaveTitle(String title) {
    return 'Eliminar e sair de «$title»?';
  }

  @override
  String get desktopRoomDeleteLeaveBody => 'Vai sair da sala e deixar de receber as mensagens, e a conversa será eliminada deste computador. Só pode voltar com um novo convite.';

  @override
  String get desktopRoomDeleteLeaveAction => 'Sair e eliminar';

  @override
  String get desktopChatsRooms => 'Salas';

  @override
  String get desktopChatsGeneralTopic => 'Geral';

  @override
  String get desktopChatsNewTopicEllipsis => 'Tópico novo…';

  @override
  String desktopChatsBranch(Object title) {
    return 'Ramo «$title»';
  }

  @override
  String get desktopChatsRename => 'Mudar o nome';

  @override
  String get desktopChatsIcon => 'Ícone';

  @override
  String get desktopChatsDeleteBranch => 'Eliminar o ramo';

  @override
  String get desktopChatsBranchIcon => 'Ícone do ramo';

  @override
  String get desktopChatsBranchIconHint => 'O ícone substitui o cardinal antes do nome. Os coloridos prometem o que há dentro: verde uma chamada, vermelho algo urgente. Os restantes são cinzentos para não competir com o nome.';

  @override
  String get desktopChatsHash => 'Cardinal';

  @override
  String desktopChatsBranchFailed(Object error) {
    return 'Não foi possível alterar os ramos: $error';
  }

  @override
  String get desktopChatsNewTopic => 'Tópico novo';

  @override
  String get desktopChatsRenameTopic => 'Mudar o nome do tópico';

  @override
  String get desktopChatsTopicName => 'Nome do tópico';

  @override
  String desktopChatsReactionFailed(Object error) {
    return 'Não foi possível guardar a reação: $error';
  }

  @override
  String desktopChatsReactionLocal(Object error) {
    return 'A reação foi aplicada localmente mas não chegou à outra pessoa: $error';
  }

  @override
  String get desktopChatsRevealFailed => 'Não foi possível mostrar o ficheiro no Finder';

  @override
  String desktopChatsVideoOpenFailed(Object error) {
    return 'Não foi possível abrir o vídeo: $error';
  }

  @override
  String get desktopChatsVideoUnavailable => 'O vídeo está indisponível';

  @override
  String desktopChatsFileFetchFailed(Object error) {
    return 'Não foi possível obter o ficheiro: $error';
  }

  @override
  String get desktopChatsSaveAttachment => 'Guardar o anexo';

  @override
  String get desktopChatsFileUnavailable => 'O ficheiro está indisponível';

  @override
  String desktopChatsSaveFailed(Object error) {
    return 'Não foi possível guardar: $error';
  }

  @override
  String desktopChatsOpenFailedWith(Object error) {
    return 'Não foi possível abrir o ficheiro: $error';
  }

  @override
  String get desktopChatsOpenFailed => 'Não foi possível abrir o ficheiro';

  @override
  String desktopChatsOpenFailedShort(Object error) {
    return 'Não foi possível abrir: $error';
  }

  @override
  String get desktopFileRiskTitle => 'Abrir este ficheiro?';

  @override
  String desktopFileRiskExtension(Object ext) {
    return 'Este ficheiro tem a extensão $ext e pode executar um programa que danifique o computador. Abra-o apenas se confiar no remetente.';
  }

  @override
  String get desktopFileRiskNoExtension => 'Este ficheiro não tem extensão, por isso o computador pode executá-lo como um programa. Abra-o apenas se confiar no remetente.';

  @override
  String desktopFileRiskMismatch(Object ext) {
    return 'O remetente apresentou este ficheiro como imagem, som, vídeo ou PDF, mas a extensão real é $ext. É assim que se disfarçam ficheiros perigosos — abra-o apenas se confiar no remetente.';
  }

  @override
  String get desktopFileRiskShowInFolder => 'Mostrar na pasta';

  @override
  String get desktopFileRiskOpenAnyway => 'Abrir mesmo assim';

  @override
  String desktopChatsPlayFailed(Object error) {
    return 'Não foi possível reproduzir: $error';
  }

  @override
  String get desktopChatsNoCallPeer => 'Não foi possível determinar a quem ligar.';

  @override
  String get desktopChatsCallsNotReady => 'O serviço de chamadas não está pronto.';

  @override
  String get desktopChatsCallInProgress => 'Já está uma chamada a decorrer.';

  @override
  String get desktopChatsEditFailed => 'Não foi possível editar a mensagem.';

  @override
  String get desktopChatsNoRecipient => 'Não foi possível determinar o destinatário.';

  @override
  String get desktopChatsDeleteMessageTitle => 'Eliminar a mensagem?';

  @override
  String get desktopChatsDeleteMessagesTitle => 'Eliminar as mensagens selecionadas?';

  @override
  String get desktopChatsDeleteOthersHint => 'As mensagens de outras pessoas serão eliminadas apenas para si.';

  @override
  String get desktopChatsDeleteForAll => 'Eliminar para todos';

  @override
  String get desktopChatsDeleteForMeOnly => 'Eliminar apenas para mim';

  @override
  String get desktopChatsDeleteForMe => 'Eliminar para mim';

  @override
  String get desktopChatsSavePrivacyBlocked => 'Esta mensagem não pode ser guardada por restrições de privacidade.';

  @override
  String get desktopChatsNothingToSave => 'O anexo não foi transferido — não há nada para guardar';

  @override
  String get desktopChatsSavedPartly => 'Guardado nos Favoritos, mas não tudo';

  @override
  String get desktopChatsSaved => 'Guardado nos Favoritos';

  @override
  String get desktopChatsForwardPrivacyBlocked => 'Esta mensagem não pode ser reencaminhada por restrições de privacidade.';

  @override
  String desktopChatsForwardFailed(Object error) {
    return 'Não foi possível reencaminhar: $error';
  }

  @override
  String get desktopChatsNothingToForward => 'O anexo não foi transferido — não há nada para reencaminhar';

  @override
  String desktopChatsForwardedPartly(Object title) {
    return 'Reencaminhado para «$title», mas não tudo';
  }

  @override
  String desktopChatsForwarded(Object title) {
    return 'Reencaminhado para «$title»';
  }

  @override
  String desktopChatsFileNotSentElsewhere(Object text) {
    return 'O ficheiro não foi enviado para a outra conversa: $text';
  }

  @override
  String get desktopChatsFileSendFailed => 'Não foi possível enviar o ficheiro.';

  @override
  String desktopChatsPremiumFiles(Object text) {
    return '$text Com o Premium pode enviar ficheiros até 1 GB.';
  }

  @override
  String get desktopChatsTypingEllipsis => 'a escrever…';

  @override
  String get desktopChatsOnline => 'em linha';

  @override
  String desktopChatsSomeoneTyping(Object name) {
    return '$name está a escrever';
  }

  @override
  String get desktopChatsLoadingList => 'A obter a lista do armazenamento local.';

  @override
  String get desktopChatsWillAppear => 'As mensagens e chamadas aparecem aqui assim que abrir uma conversa.';

  @override
  String get desktopRoomNoOpenHere => 'Não é possível abrir uma conversa a partir daqui';

  @override
  String get desktopRoomIdCopied => 'O ID foi copiado';

  @override
  String get desktopRoomAwaiting => 'À espera de aprovação';

  @override
  String get desktopRoomBlocked => 'Bloqueado';

  @override
  String get desktopRoomCopied => 'Copiado';

  @override
  String get desktopRoomChangeRole => 'Mudar o papel';

  @override
  String get desktopRoomTransfer => 'Transferir a propriedade';

  @override
  String get desktopRoomBlockMember => 'Bloquear';

  @override
  String get desktopRoomKick => 'Remover';

  @override
  String get desktopRoomKickTitle => 'Remover o membro?';

  @override
  String desktopRoomKickBody(Object name) {
    return '$name perderá o acesso à sala. Um novo convite trá-lo de volta.';
  }

  @override
  String get desktopRoomBlockTitle => 'Bloquear o membro?';

  @override
  String desktopRoomBlockBody(Object name) {
    return '$name não poderá voltar à sala, mesmo com convite, enquanto o bloqueio durar.';
  }

  @override
  String get desktopRoomTransferTitle => 'Transferir a propriedade da sala?';

  @override
  String desktopRoomTransferBody(Object name) {
    return '$name passa a proprietário e você a administrador. Só o novo proprietário pode desfazer.';
  }

  @override
  String get desktopRoomTransferAction => 'Transferir';

  @override
  String get desktopRoomClearTitle => 'Limpar o histórico?';

  @override
  String get desktopRoomClearBody => 'Todas as mensagens da sala serão eliminadas neste dispositivo.';

  @override
  String get desktopRoomLeaveTitle => 'Sair da sala?';

  @override
  String get desktopRoomLeaveBody => 'Deixará de receber mensagens. Para voltar é preciso um novo convite.';

  @override
  String get desktopRoomLeave => 'Sair';

  @override
  String get desktopRoomInvite => 'Convidar';

  @override
  String get desktopRoomCopyId => 'Copiar o ID da sala';

  @override
  String get desktopRoomMuteOff => 'Desligar as notificações';

  @override
  String get desktopRoomUnarchive => 'Tirar do arquivo';

  @override
  String get desktopRoomLeaveRoom => 'Sair da sala';

  @override
  String get desktopRoomUntitled => 'Sem nome';

  @override
  String get desktopRoomCopyInvite => 'Copiar o convite';

  @override
  String get desktopRoomInviteCardTitle => 'Convite para sala';

  @override
  String get desktopRoomInviteCardHint => 'Abra o cartão para ver a sala e entrar.';

  @override
  String get desktopRoomInviteAlreadyMember => 'Já está na sala';

  @override
  String get desktopRoomInviteApprovalRequired => 'Aprovação necessária';

  @override
  String get desktopRoomInviteDirectJoin => 'Entrada direta';

  @override
  String get desktopRoomInviteWithHistory => 'com histórico';

  @override
  String get desktopRoomInviteWithoutHistory => 'sem histórico';

  @override
  String desktopRoomInviteInvitedBy(String name) {
    return 'Convite de $name';
  }

  @override
  String get desktopRoomInviteHistoryOn => 'Histórico para novos membros ativado';

  @override
  String get desktopRoomInviteHistoryOff => 'Histórico para novos membros desativado';

  @override
  String get desktopRoomInviteJoin => 'Entrar';

  @override
  String get desktopRoomInviteRequestAccess => 'Pedir acesso';

  @override
  String get desktopRoomInviteOpenRequest => 'Abrir pedido';

  @override
  String get desktopRoomInviteOpenRoom => 'Abrir sala';

  @override
  String desktopRoomInviteReplyQuote(String title) {
    return 'Convite para «$title»';
  }

  @override
  String get desktopRoomSound => 'Som';

  @override
  String get desktopRoomTabInfo => 'Info';

  @override
  String get desktopRoomTabMembers => 'Membros';

  @override
  String get desktopRoomTabMedia => 'Media';

  @override
  String get desktopRoomTopics => 'TÓPICOS';

  @override
  String desktopRoomTopicsCount(Object count) {
    return 'TÓPICOS · $count';
  }

  @override
  String get desktopRoomDescription => 'Descrição';

  @override
  String get desktopRoomNotes => 'NOTAS';

  @override
  String get desktopRoomInformation => 'Informação';

  @override
  String get desktopRoomId => 'ID da sala';

  @override
  String get desktopRoomInviteLink => 'Ligação de convite · clique para copiar';

  @override
  String get desktopRoomFavouriteHint => 'Um mosaico na barra e um lugar no topo da lista';

  @override
  String get desktopRoomArchiveHint => 'Ocultar a sala da lista principal';

  @override
  String get desktopRoomNoMembers => 'Sem membros';

  @override
  String desktopRoomMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count membros',
      one: '$count membro',
    );
    return '$_temp0';
  }

  @override
  String get desktopRoomNobodyFound => 'Ninguém encontrado';

  @override
  String get desktopRoomMembersUnavailable => 'A lista de membros está indisponível.';

  @override
  String get desktopRoomInCall => 'NA CHAMADA';

  @override
  String get desktopRoomOnline => 'EM LINHA';

  @override
  String get desktopRoomOffline => 'SEM LIGAÇÃO';

  @override
  String get desktopRoomShowAllMembers => 'Mostrar todos';

  @override
  String desktopRoomMoreHidden(Object count) {
    return 'Mais $count — use a procura acima';
  }

  @override
  String get desktopRoomSearchMember => 'Procurar um membro';

  @override
  String get desktopRoomJoinRequests => 'Pedidos de adesão';

  @override
  String get desktopRoomAccept => 'Aceitar';

  @override
  String get desktopRoomDecline => 'Recusar';

  @override
  String get desktopRoomRoleOwner => 'Proprietário';

  @override
  String get desktopRoomRoleAdmin => 'Administrador';

  @override
  String get desktopRoomRoleModerator => 'Moderador';

  @override
  String get desktopRoomRoleRestricted => 'Restrito';

  @override
  String get desktopRoomRoleGuest => 'Convidado';

  @override
  String get desktopContactBlockTitle => 'Bloquear?';

  @override
  String get desktopContactUnblockTitle => 'Desbloquear?';

  @override
  String get desktopContactBlockBody => 'Esta pessoa deixará de poder enviar-lhe mensagens e ligar-lhe.';

  @override
  String get desktopContactUnblockBody => 'Esta pessoa poderá voltar a contactá-lo.';

  @override
  String get desktopContactBlock => 'Bloquear';

  @override
  String get desktopContactCallsNotReady => 'O serviço de chamadas ainda não está pronto';

  @override
  String get desktopContactCallInProgress => 'Já está uma chamada a decorrer';

  @override
  String desktopContactCallFailed(Object error) {
    return 'Não foi possível iniciar a chamada: $error';
  }

  @override
  String get desktopContactAutoDelete => 'Eliminação automática de mensagens';

  @override
  String get desktopContactAutoDeleteUpdated => 'A eliminação automática foi atualizada';

  @override
  String get desktopContactClearBody => 'Todas as mensagens desta conversa serão eliminadas neste dispositivo.';

  @override
  String get desktopContactDeleteBody => 'A conversa será totalmente removida deste dispositivo.';

  @override
  String get desktopContactOff => 'Desligado';

  @override
  String get desktopContactDisable => 'Desligar';

  @override
  String get desktopContactDay1 => '1 dia';

  @override
  String get desktopContactDays7 => '7 dias';

  @override
  String get desktopContactDays30 => '30 dias';

  @override
  String get desktopContactHour1 => '1 hora';

  @override
  String desktopContactMinutes(Object value) {
    return '$value min';
  }

  @override
  String get desktopContactOffline => 'sem ligação';

  @override
  String desktopContactSeenAt(Object time) {
    return 'visto às $time';
  }

  @override
  String get desktopContactSeenYesterday => 'visto ontem';

  @override
  String desktopContactSeenOn(Object date) {
    return 'visto a $date';
  }

  @override
  String get desktopContactCopyId => 'Copiar o ID';

  @override
  String get desktopContactCopyIdShort => 'Copiar ID';

  @override
  String get desktopContactDisappearing => 'Eliminação automática nos meus dispositivos';

  @override
  String get desktopContactDeleteChat => 'Eliminar a conversa';

  @override
  String get desktopContactCall => 'Chamada';

  @override
  String get desktopContactBlockShort => 'Bloq.';

  @override
  String get desktopContactSecurity => 'Segurança';

  @override
  String get desktopContactVerify => 'Verificar o contacto';

  @override
  String get desktopContactArchiveHint => 'Ocultar a conversa da lista principal';

  @override
  String get desktopThreadMessageHint => 'Mensagem…';

  @override
  String get desktopThreadPasteFailed => 'Não foi possível colar a imagem';

  @override
  String get desktopThreadNoScheduleEdit => 'Uma edição não pode ser agendada — altera algo já enviado';

  @override
  String desktopThreadWillLeave(Object when) {
    return 'Sairá $when';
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
    return 'Selecionados: $count';
  }

  @override
  String get desktopThreadDisappearingOn => 'A eliminação automática está ligada — apenas nos meus dispositivos';

  @override
  String get desktopThreadCallAction => 'Ligar';

  @override
  String get desktopThreadCallRoom => 'Chamada em grupo';

  @override
  String get desktopThreadVideoCall => 'Videochamada';

  @override
  String get desktopThreadSearchShortcut => 'Procurar na conversa  Cmd F';

  @override
  String get desktopThreadHideDetails => 'Ocultar os detalhes';

  @override
  String get desktopThreadShowDetails => 'Mostrar os detalhes';

  @override
  String get desktopThreadMore => 'Mais';

  @override
  String get desktopThreadPinned => 'Mensagem afixada';

  @override
  String get desktopThreadNoMatches => 'sem correspondências';

  @override
  String get desktopThreadSearchHint => 'Procurar na conversa…';

  @override
  String get desktopThreadPrevMatch => 'Anterior (Shift F3)';

  @override
  String get desktopThreadNextMatch => 'Seguinte (F3)';

  @override
  String get desktopThreadCloseEsc => 'Fechar (Esc)';

  @override
  String get desktopThreadNewMessages => 'Mensagens novas';

  @override
  String desktopThreadUnreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count por ler',
      one: '$count por ler',
    );
    return '$_temp0';
  }

  @override
  String get desktopThreadToday => 'Hoje';

  @override
  String get desktopThreadYesterday => 'Ontem';

  @override
  String get desktopProfileEmojiStatus => 'Estado com emoji';

  @override
  String get desktopProfileClearStatus => 'Remover o estado';

  @override
  String get desktopProfileEmojiStatusPremiumOnly => 'O estado com emoji faz parte do Premium; a subscrição faz-se na app do telemóvel';

  @override
  String get desktopProfileCosmeticPremiumOnly => 'Esta moldura ou capa faz parte do Premium; a subscrição faz-se na app do telemóvel';

  @override
  String desktopProfileApplyFailed(Object error) {
    return 'Não foi possível aplicar: $error';
  }

  @override
  String get desktopProfileAvatarFrame => 'Moldura do avatar';

  @override
  String get desktopProfileCover => 'Capa do perfil';

  @override
  String get desktopProfileNoFrame => 'Sem moldura';

  @override
  String get desktopProfileNoCover => 'Sem capa';

  @override
  String get desktopProfileReadFailed => 'Não foi possível ler o ficheiro';

  @override
  String get desktopProfilePhotoUpdated => 'A foto de perfil foi atualizada';

  @override
  String desktopProfilePhotoFailed(Object error) {
    return 'Não foi possível atualizar a foto: $error';
  }

  @override
  String desktopProfilePhotoRemoveFailed(Object error) {
    return 'Não foi possível remover a foto: $error';
  }

  @override
  String get desktopProfileMine => 'O meu perfil';

  @override
  String get desktopProfileEdit => 'Editar';

  @override
  String get desktopProfileName => 'Nome';

  @override
  String get desktopProfileChangePhoto => 'Mudar a foto';

  @override
  String get desktopProfileFrameShort => 'Moldura';

  @override
  String get desktopProfileCoverShort => 'Capa';

  @override
  String get desktopProfileStatus => 'Estado';

  @override
  String get desktopProfileAppearanceHint => 'Tema, acento e fundo da conversa';

  @override
  String get desktopProfileAbout => 'Sobre mim';

  @override
  String get desktopProfileEmpty => 'Por preencher';

  @override
  String get desktopProfilePhoto => 'Foto de perfil';

  @override
  String get desktopProfileReplacePhoto => 'Substituir a foto';

  @override
  String get desktopProfilePickPhoto => 'Escolher uma foto';

  @override
  String get desktopProfilePickedHere => 'Escolhida neste computador';

  @override
  String get desktopProfileSyncedWithPhone => 'Sincronizada com o telemóvel';

  @override
  String get desktopProfileNotPicked => 'Por escolher';

  @override
  String get desktopProfileRemovePhoto => 'Remover a foto';

  @override
  String get desktopProfileInitialsStay => 'Ficam as iniciais';

  @override
  String get desktopAvatarOpen => 'Abrir foto';

  @override
  String get desktopAvatarCropTitle => 'Recortar foto';

  @override
  String get desktopAvatarCropHint => 'Arraste a foto; a roda do rato faz zoom';

  @override
  String get desktopAvatarRemoveConfirmTitle => 'Eliminar a foto?';

  @override
  String get desktopAvatarRemoveConfirmBody => 'Em vez da foto serão mostradas as iniciais.';

  @override
  String get desktopAvatarRemoveOnPhone => 'Eliminar no telemóvel';

  @override
  String get desktopRoomPhotoUpdated => 'Foto do grupo atualizada';

  @override
  String get desktopRoomPhotoRemoved => 'Foto do grupo eliminada';

  @override
  String desktopRoomPhotoFailed(String error) {
    return 'Não foi possível alterar a foto do grupo: $error';
  }

  @override
  String get desktopProfileAccount => 'Conta';

  @override
  String get desktopProfileRecovery => 'Recuperação';

  @override
  String get desktopProfileRecoveryHint => 'Este computador está ligado ao telemóvel e não guarda a sua própria frase de recuperação: a cópia e o kit de recuperação devolvem a conta.';

  @override
  String get desktopProfileDevicesHint => 'Computadores e telemóveis ligados';

  @override
  String get desktopProfileFrameCaps => 'MOLDURA DO AVATAR';

  @override
  String get desktopGalleryMedia => 'Media';

  @override
  String get desktopGalleryFiles => 'Ficheiros';

  @override
  String get desktopGalleryLinks => 'Ligações';

  @override
  String get desktopGalleryNoMedia => 'Sem media';

  @override
  String get desktopGalleryNoFiles => 'Sem ficheiros';

  @override
  String get desktopGalleryNoAudio => 'Sem áudio';

  @override
  String get desktopGalleryLoadFailed => 'Não foi possível carregar os anexos';

  @override
  String get desktopGalleryRetry => 'Tentar novamente';

  @override
  String get desktopSendMediaDroppedOnSwitch => 'Os ficheiros não foram enviados — a janela de envio fechou ao mudar de conversa.';

  @override
  String get desktopGalleryNoLinks => 'Sem ligações';

  @override
  String get desktopGalleryPathCopied => 'O caminho foi copiado';

  @override
  String get desktopGalleryOpen => 'Abrir';

  @override
  String get desktopGalleryView => 'Ver';

  @override
  String get desktopGalleryOpenInSystem => 'Abrir no sistema';

  @override
  String get desktopGalleryRevealFinder => 'Mostrar no Finder';

  @override
  String get desktopGalleryRevealExplorer => 'Mostrar no Explorador';

  @override
  String get desktopGalleryOpenFolder => 'Abrir a pasta';

  @override
  String get desktopGalleryCopyPath => 'Copiar o caminho';

  @override
  String desktopGalleryBytes(Object value) {
    return '$value B';
  }

  @override
  String get desktopGalleryZeroBytes => '0 B';

  @override
  String desktopOutgoingFolderSingle(Object name) {
    return 'a pasta «$name» não pode ser enviada';
  }

  @override
  String get desktopOutgoingFoldersMany => 'as pastas não podem ser enviadas';

  @override
  String desktopOutgoingTooLargeOne(Object name, Object limit) {
    return '«$name» é maior do que $limit MB';
  }

  @override
  String desktopOutgoingTooLargeMany(int count, Object limit) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ficheiros são maiores do que $limit MB',
      one: '$count ficheiro é maior do que $limit MB',
    );
    return '$_temp0';
  }

  @override
  String desktopOutgoingEmptyOne(Object name) {
    return '«$name» está vazio';
  }

  @override
  String desktopOutgoingEmptyMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ficheiros estão vazios',
      one: '$count ficheiro está vazio',
    );
    return '$_temp0';
  }

  @override
  String desktopOutgoingUnreadableOne(Object name) {
    return 'não foi possível ler «$name»';
  }

  @override
  String desktopOutgoingUnreadableMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ficheiros não puderam ser lidos',
      one: '$count ficheiro não pôde ser lido',
    );
    return '$_temp0';
  }

  @override
  String get desktopOutgoingSending => 'Envio';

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
    return '$count media';
  }

  @override
  String desktopOutgoingAudios(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count áudios',
      one: '$count áudios',
    );
    return '$_temp0';
  }

  @override
  String desktopOutgoingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ficheiros',
      one: '$count ficheiros',
    );
    return '$_temp0';
  }

  @override
  String get desktopCallsPickOne => 'Escolha uma chamada à esquerda';

  @override
  String get desktopCallsPickHint => 'Aqui aparecem os detalhes e um botão para ligar de volta';

  @override
  String get desktopCallsNone => 'Ainda não há chamadas';

  @override
  String get desktopCallsNoneHint => 'O histórico aparece depois da primeira chamada';

  @override
  String get desktopCallsOutgoing => 'Efetuada';

  @override
  String get desktopCallsIncoming => 'Recebida';

  @override
  String get desktopCallsGroup => 'em grupo';

  @override
  String get desktopCallsVideoKind => 'vídeo';

  @override
  String get desktopCallsAudioKind => 'áudio';

  @override
  String get desktopCallsMissed => 'perdida';

  @override
  String desktopPhotoCopyFailed(Object error) {
    return 'Não foi possível copiar: $error';
  }

  @override
  String get desktopPhotoSave => 'Guardar a foto';

  @override
  String get desktopPhotoSaved => 'Guardado';

  @override
  String desktopPhotoRevealFailed(Object error) {
    return 'Não foi possível mostrar no Finder: $error';
  }

  @override
  String get desktopPhotoLoadFailed => 'Não foi possível carregar';

  @override
  String get desktopPhotoZoomOut => 'Reduzir';

  @override
  String get desktopPhotoZoomReset => 'Repor o zoom';

  @override
  String get desktopPhotoZoomIn => 'Ampliar';

  @override
  String get desktopPhotoCopy => 'Copiar';

  @override
  String desktopBubbleForwardedFrom(Object from) {
    return 'Reencaminhado de $from';
  }

  @override
  String get desktopBubbleAudioFile => 'Ficheiro de áudio';

  @override
  String get desktopBubbleTranslating => 'A traduzir…';

  @override
  String get desktopBubbleTranslation => 'TRADUÇÃO';

  @override
  String get desktopBubbleEdited => 'editado';

  @override
  String get desktopBubbleMoreReactions => 'Mais reações';

  @override
  String get desktopBubbleRoleOwner => 'proprietário';

  @override
  String get desktopBubbleRoleAdmin => 'admin';

  @override
  String get desktopBubbleRoleMod => 'mod';

  @override
  String get desktopBubbleSpeed => 'Velocidade de reprodução';

  @override
  String get desktopSpotlightGoChats => 'Ir para as conversas';

  @override
  String get desktopSpotlightGoRooms => 'Ir para as salas';

  @override
  String get desktopSpotlightGoContacts => 'Ir para os contactos';

  @override
  String get desktopSpotlightGoCalls => 'Ir para as chamadas';

  @override
  String get desktopSpotlightSelect => 'selecionar';

  @override
  String get desktopSpotlightOpen => 'abrir';

  @override
  String get desktopSpotlightClose => 'fechar';

  @override
  String get desktopSpotlightRoom => 'Sala';

  @override
  String get desktopSpotlightMessage => 'Mensagem';

  @override
  String get desktopSpotlightCommand => 'Comando';

  @override
  String get desktopComposerCancelRec => 'Cancelar a gravação';

  @override
  String desktopComposerRecording(Object time) {
    return 'A gravar  $time';
  }

  @override
  String get desktopComposerSendVoice => 'Enviar a mensagem de voz';

  @override
  String get desktopComposerAttach => 'Anexar';

  @override
  String get desktopComposerEmoji => 'Emoji e autocolantes';

  @override
  String get desktopComposerRecordVoice => 'Gravar uma mensagem de voz';

  @override
  String get desktopComposerVoiceUnsupported => 'Não é possível gravar mensagens de voz neste computador.';

  @override
  String get desktopComposerEnterSends => 'Enter envia · Shift+Enter quebra a linha';

  @override
  String get desktopComposerEnterNewline => 'Enter quebra a linha · Shift+Enter envia';

  @override
  String get desktopComposerEditing => 'Edição';

  @override
  String desktopComposerReplyTo(Object name) {
    return 'Resposta · $name';
  }

  @override
  String get desktopComposerCancelAction => 'Cancelar';

  @override
  String get desktopComposerSendHint => 'Enviar · Enter\nBotão direito para enviar mais tarde';

  @override
  String get desktopComposerWriteFirst => 'Escreva primeiro uma mensagem';

  @override
  String desktopComposerToTopic(Object title) {
    return 'para o tópico «$title»';
  }

  @override
  String get desktopShortcutsNavigation => 'Navegação';

  @override
  String get desktopShortcutsTabs => 'Conversas · Salas · Chamadas · Contactos';

  @override
  String get desktopShortcutsSearchAll => 'Procurar em conversas e mensagens';

  @override
  String get desktopShortcutsPrevNext => 'Conversa anterior / seguinte';

  @override
  String get desktopShortcutsInChat => 'Numa conversa';

  @override
  String get desktopShortcutsFindHere => 'Procurar nesta conversa';

  @override
  String get desktopShortcutsSend => 'Enviar (configurável)';

  @override
  String get desktopShortcutsNewline => 'Quebra de linha';

  @override
  String get desktopShortcutsPaste => 'Colar uma imagem da área de transferência';

  @override
  String get desktopShortcutsApp => 'Aplicação';

  @override
  String get desktopShortcutsThisHelp => 'Esta ajuda';

  @override
  String get desktopShortcutsCloseWindow => 'Fechar a janela ou a procura';

  @override
  String get desktopShortcutsTray => 'Minimizar para a bandeja';

  @override
  String get desktopShortcutsTitle => 'Atalhos de teclado';

  @override
  String get desktopShortcutsUnread => 'Conversa não lida anterior / seguinte';

  @override
  String get desktopShortcutsFolders => 'Pasta anterior / seguinte';

  @override
  String get desktopShortcutsMute => 'Silenciar / reativar o som da conversa';

  @override
  String get desktopShortcutsCloseChat => 'Fechar o painel e depois a conversa';

  @override
  String get desktopChatMutedToast => 'Conversa silenciada';

  @override
  String get desktopChatUnmutedToast => 'Som da conversa reativado';

  @override
  String get desktopChatsFolderReadAll => 'Marcar tudo como lido';

  @override
  String get desktopMediaCancelSend => 'Cancelar o envio';

  @override
  String get desktopMenuRetrySend => 'Tentar enviar novamente';

  @override
  String get desktopVoiceNotSent => 'Mensagem de voz não enviada';

  @override
  String get desktopContactsGlobalSearch => 'Pesquisa global';

  @override
  String get desktopSettingsNetworkSubtitle => 'Proxy, Tor e rotas alternativas para os servidores';

  @override
  String get desktopSettingsNetworkKeywords => 'rede, proxy, socks, tor, orbot, vpn, bloqueio, espelho, sem internet, ligação';

  @override
  String get desktopNetworkOpen => 'Configurar a rede…';

  @override
  String get desktopProxyLinkTitle => 'Usar este proxy?';

  @override
  String desktopProxyLinkBody(String host) {
    return 'Quando os servidores do Secretly não estiverem acessíveis diretamente, a app passará por $host. O dono do proxy não vê o conteúdo, mas vê que usa o Secretly.';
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
      other: '$count chamadas perdidas',
      one: '$count chamada perdida',
    );
    return '$_temp0';
  }

  @override
  String get desktopOwnDeviceRemoved => 'Este dispositivo foi desligado da sua conta. Novas mensagens já não chegam aqui. As conversas no dispositivo foram mantidas.';

  @override
  String get desktopThreadMessageGone => 'Mensagem não encontrada — pode ter sido apagada';

  @override
  String desktopThreadPinnedOf(int index, int total) {
    return 'Fixada $index de $total';
  }

  @override
  String get desktopSendSpoilerOn => 'Ocultar com spoiler';

  @override
  String get desktopSendSpoilerOff => 'Remover spoiler';

  @override
  String get desktopSendViewOnceOn => 'Visualização única';

  @override
  String get desktopSendViewOnceOff => 'Visualização normal';

  @override
  String get desktopSendCaptionAbove => 'Legenda acima do conteúdo';

  @override
  String get desktopSendCaptionBelow => 'Legenda abaixo do conteúdo';

  @override
  String get desktopMediaSending => 'A enviar…';

  @override
  String desktopMediaSendingOf(Object total) {
    return 'A enviar… · $total';
  }

  @override
  String get desktopMediaRetryDownload => 'Repetir a transferência';

  @override
  String get desktopMediaImage => 'Imagem';

  @override
  String desktopMediaDownloading(Object size) {
    return 'A transferir… · $size';
  }

  @override
  String get desktopMediaDownload => 'Transferir';

  @override
  String get desktopSendAsMedia => 'Enviar como media';

  @override
  String get desktopSendAsFiles => 'Enviar como ficheiros';

  @override
  String get desktopSendUngroup => 'Não agrupar';

  @override
  String get desktopSendGroup => 'Agrupar';

  @override
  String get desktopSendAddFiles => 'Adicionar ficheiros…';

  @override
  String get desktopSendDropHere => 'Largue para adicionar';

  @override
  String get desktopSendCloseEsc => 'Fechar · Esc';

  @override
  String desktopSendToDestination(Object destination) {
    return 'para «$destination»';
  }

  @override
  String get desktopSendCaptionHint => 'Adicionar uma legenda…';

  @override
  String get desktopSendEmoji => 'Emoji';

  @override
  String get desktopSendRemove => 'Remover';

  @override
  String get desktopSendEnter => 'Enviar · Enter';

  @override
  String get desktopSendShiftEnter => 'Enviar · Shift+Enter';

  @override
  String get desktopCallCtlShareStop => 'Parar a partilha';

  @override
  String get desktopCallCtlShare => 'Partilha de ecrã';

  @override
  String desktopAbsenceDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '$count dia',
    );
    return '$_temp0';
  }

  @override
  String desktopAbsencePastFanout(Object days) {
    return 'Este computador esteve sem ligação $days. Nesse tempo os remetentes deixaram de cifrar mensagens para ele, e parte do histórico não chegará aqui. No telemóvel está intacto — abra lá as conversas necessárias e o histórico recente é sincronizado.';
  }

  @override
  String desktopAbsenceWithinWindow(Object days) {
    return 'Este computador esteve sem ligação $days. As mensagens ficam uma semana no servidor, por isso parte delas pode não se ter conservado para ele. No telemóvel estão intactas.';
  }

  @override
  String get desktopAbsenceGotIt => 'Entendido';

  @override
  String get desktopNavContacts => 'Contactos';

  @override
  String get desktopChatNotFound => 'A conversa não foi encontrada';

  @override
  String desktopUnreadTitle(Object count) {
    return 'Secretly — $count por ler';
  }

  @override
  String get desktopRoomsNone => 'Ainda não há salas';

  @override
  String get desktopRoomsNoneHint => 'Crie uma sala no telemóvel — aparece aqui automaticamente';

  @override
  String get desktopRoomsPickOne => 'Escolha uma sala à esquerda';

  @override
  String get desktopScheduleTitle => 'Enviar mais tarde';

  @override
  String get desktopScheduleInHour => 'Daqui a uma hora';

  @override
  String get desktopScheduleTonight => 'Hoje às 19:00';

  @override
  String get desktopScheduleTomorrow => 'Amanhã às 9:00';

  @override
  String get desktopScheduleInWeek => 'Daqui a uma semana';

  @override
  String desktopScheduleTodayAt(Object time) {
    return 'hoje às $time';
  }

  @override
  String desktopScheduleTomorrowAt(Object time) {
    return 'amanhã às $time';
  }

  @override
  String desktopScheduleOnAt(Object date, Object time) {
    return '$date às $time';
  }

  @override
  String get desktopScheduleHint => 'A mensagem sai sozinha à hora escolhida — mesmo com a janela fechada, será enviada no próximo arranque.';

  @override
  String get desktopSchedulePickTime => 'Escolher a hora…';

  @override
  String get desktopDevicesSearching => 'A procurar dispositivos…';

  @override
  String get desktopDevicesNoCameras => 'Não foram encontradas câmaras. Talvez a aplicação não tenha acesso nas definições do sistema.';

  @override
  String get desktopDevicesNoMics => 'Não foram encontrados microfones. Talvez a aplicação não tenha acesso nas definições do sistema.';

  @override
  String get desktopDevicesOutputHint => 'Para onde sai o som escolhe-se dentro da chamada — pelo sinal junto a «Microfone». É aí que a aplicação muda sozinha para os auscultadores quando os ligam.';

  @override
  String get desktopDevicesSystemDefault => 'Como no sistema';

  @override
  String get desktopRailSettings => 'Definições   Cmd ,';

  @override
  String get desktopRailConnected => 'Ligado';

  @override
  String get desktopRailConnecting => 'A ligar…';

  @override
  String get desktopRailOffline => 'Sem ligação';

  @override
  String desktopRailProfile(Object status) {
    return 'Perfil   Cmd P   ·   $status';
  }

  @override
  String get desktopEmojiSmileys => 'Sorrisos e emoções';

  @override
  String get desktopEmojiPeople => 'Pessoas e corpo';

  @override
  String get desktopEmojiNature => 'Natureza';

  @override
  String get desktopEmojiFood => 'Comida e bebida';

  @override
  String get desktopEmojiTravel => 'Viagens';

  @override
  String get desktopEmojiActivities => 'Atividades';

  @override
  String get desktopEmojiObjects => 'Objetos';

  @override
  String get desktopEmojiSymbols => 'Símbolos';

  @override
  String get desktopEmojiFlags => 'Bandeiras';

  @override
  String get desktopEmojiOther => 'Outros';

  @override
  String get desktopLockedTitle => 'O Secretly está bloqueado';

  @override
  String get desktopLockedTouchIdPrompt => 'Confirme a sua identidade com o Touch ID para continuar.';

  @override
  String get desktopLockedPasswordPrompt => 'Confirme com a palavra-passe do dispositivo para continuar.';

  @override
  String get desktopLockedUnlock => 'Desbloquear';

  @override
  String get desktopLockedWaiting => 'A aguardar confirmação…';

  @override
  String get desktopLockedFailed => 'Não foi possível confirmar a sua identidade.';

  @override
  String get desktopLockedNoService => 'O serviço de identidade não está disponível neste computador. Reinicie o Secretly ou o computador. Se não resolver, escreva ao suporte a partir do telemóvel.';

  @override
  String get desktopEmojiTabEmoji => 'Emojis';

  @override
  String get desktopEmojiTabStickers => 'Autocolantes';

  @override
  String get desktopEmojiRecents => 'Recentes';

  @override
  String get desktopEmojiNothingFound => 'Nada encontrado';

  @override
  String get desktopEmojiSearchHint => 'Procurar emojis';

  @override
  String get desktopStickersSearchHint => 'Procurar autocolantes';

  @override
  String get desktopGifSearchHint => 'Procurar GIFs';

  @override
  String get desktopGifUnavailable => 'Os GIFs não estão disponíveis nesta janela';

  @override
  String get desktopStickerPacksSoon => 'Packs de autocolantes em breve';

  @override
  String get desktopCallFullscreen => 'Ecrã inteiro';

  @override
  String get desktopCallPinWindow => 'Manter sobre as outras janelas';

  @override
  String get desktopCallUnpinWindow => 'Deixar de manter por cima';

  @override
  String get desktopCallsOwnWindow => 'Chamada numa janela separada';

  @override
  String get desktopCallsOwnWindowHint => 'A chamada abre na sua própria janela: pode movê-la para outro ecrã ou mantê-la sobre outras apps.';

  @override
  String get desktopCallExitFullscreen => 'Sair do ecrã inteiro';

  @override
  String get desktopCallDialing => 'A chamar…';

  @override
  String get desktopCallEnded => 'Terminada';

  @override
  String desktopCallEncryptedFor(Object duration) {
    return 'Encriptada · $duration';
  }

  @override
  String get desktopCallReturn => 'Voltar';

  @override
  String get desktopCallInProgress => 'Chamada a decorrer';

  @override
  String desktopCallInProgressWith(Object title) {
    return 'Chamada a decorrer · $title';
  }

  @override
  String get desktopCallAnswer => 'Atender';

  @override
  String get desktopCallAnswerVideo => 'Atender com vídeo';

  @override
  String get desktopCallAnswerText => 'Por texto';

  @override
  String get desktopTimeYesterday => 'ontem';

  @override
  String get desktopForwardTitle => 'Reencaminhar para…';

  @override
  String get desktopForwardSearchHint => 'Procurar conversa ou sala';

  @override
  String get desktopForwardNoChats => 'Sem conversas disponíveis';

  @override
  String get desktopForwardKindDirect => 'Conversa direta';

  @override
  String get desktopContactsSearchHint => 'Procurar contactos';

  @override
  String get desktopContactsEmpty => 'Ainda ninguém. Adicione um contacto por ID ou link de convite.';

  @override
  String desktopContactsNothingFor(Object query) {
    return 'Nada encontrado para «$query».';
  }

  @override
  String get desktopContactsPick => 'Escolha um contacto';

  @override
  String get desktopContactsCardRight => 'O cartão vai aparecer à direita.';

  @override
  String get desktopContactsWrite => 'Escrever mensagem';

  @override
  String get desktopVideoTitle => 'Vídeo';

  @override
  String get desktopViewerCloseEsc => 'Fechar  Esc';

  @override
  String get desktopVideoPlayFailed => 'Não foi possível reproduzir o vídeo';

  @override
  String get desktopKeySpace => 'Espaço';

  @override
  String get desktopWindowMinimize => 'Minimizar';

  @override
  String get desktopWindowMaximize => 'Maximizar';

  @override
  String get desktopWindowClose => 'Fechar';

  @override
  String get desktopWindowBack => 'Anterior';

  @override
  String get desktopWindowForward => 'Seguinte';

  @override
  String get desktopSearchEverything => 'Conversas, pessoas, mensagens, ficheiros';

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
  String get desktopSyncSyncing => 'A sincronizar…';

  @override
  String desktopSyncLoadingMessages(int count) {
    return 'A carregar mensagens · $count';
  }

  @override
  String get desktopSyncReconnecting => 'A reconectar…';

  @override
  String get desktopDetailsShare => 'Partilhar';

  @override
  String get desktopDetailsHide => 'Ocultar';

  @override
  String get desktopDetailsMore => 'Mais';

  @override
  String get desktopDetailsChangeCover => 'Mudar a capa';

  @override
  String desktopDetailsFrame(Object name) {
    return 'Moldura «$name»';
  }

  @override
  String get desktopApply => 'Aplicar';

  @override
  String get desktopAccentAppliesTo => 'Botões, seleções e anéis. O balão mantém o seu estilo — escolhe-se abaixo.';

  @override
  String get desktopTranslateUnknownSource => 'Não foi possível detetar o idioma da mensagem';

  @override
  String get desktopTranslateUnsupported => 'O tradutor do sistema não conhece este par de idiomas';

  @override
  String get desktopTranslateNeedsDownload => 'O idioma não foi transferido. Definições do Sistema → Geral → Idioma e região → Idiomas de tradução';

  @override
  String get desktopTranslateFailed => 'Não foi possível traduzir';

  @override
  String get desktopNewChatSearchHint => 'Procurar nos contactos';

  @override
  String get desktopNewChatNoContacts => 'Ainda sem contactos';

  @override
  String get desktopNewChatNobodyFound => 'Ninguém encontrado';

  @override
  String get desktopMentionEveryone => 'Todos os participantes';

  @override
  String get desktopMentionAdmins => 'Administradores';

  @override
  String get desktopMentionEveryoneHint => 'Chamar todos na sala';

  @override
  String get desktopMentionAdminsHint => 'Chamar o dono e os administradores';

  @override
  String desktopClearForPeer(Object name) {
    return 'Limpar também o histórico de $name';
  }

  @override
  String get desktopClearForPeerHint => 'As mensagens vão desaparecer no dispositivo dele e em todos os seus. Isto não pode ser anulado.';

  @override
  String get desktopRoomClearForAll => 'Também para todos os membros da sala';

  @override
  String get desktopRoomClearForAllHint => 'As mensagens também desaparecem para os outros. Não é possível anular.';

  @override
  String get desktopGifNoKey => 'GIFs indisponíveis: compilação sem chave GIPHY';

  @override
  String get desktopGifConnectionLost => 'A ligação caiu. Tente novamente';

  @override
  String get desktopNotesHint => 'O que reter desta conversa…';

  @override
  String get desktopNotesPrivate => 'Visível apenas para si. Não é enviado, não aparece na conversa e não entra na cópia de segurança — fica neste computador, na mesma base encriptada das mensagens.';

  @override
  String get desktopEmojiSearchShort => 'Procurar emojis…';

  @override
  String get desktopNotifOpen => 'Abrir';

  @override
  String get desktopLinkPreviewLoading => 'Pré-visualização do link…';

  @override
  String get desktopLinkPreviewOff => 'Sem pré-visualização';

  @override
  String get desktopDropToSend => 'Largue para enviar';

  @override
  String get desktopDropEncrypted => 'Os ficheiros são encriptados antes do envio';

  @override
  String get desktopDetailsPickChat => 'Escolha uma conversa';

  @override
  String get desktopDetailsEmptyHint => 'Os dados da pessoa ou da sala\nvão aparecer aqui.';

  @override
  String get desktopMemberWrite => 'Escrever';

  @override
  String get desktopShowPanel => 'Mostrar o painel';

  @override
  String get desktopHidePanel => 'Ocultar o painel';

  @override
  String get desktopNotifOff => 'As notificações estão desligadas';

  @override
  String get desktopSettingsSearchHint => 'Encontrar uma definição';

  @override
  String get desktopUnlockPrompt => 'Desbloquear o Secretly';

  @override
  String get desktopEnableLockPrompt => 'Confirme para ativar o bloqueio do Secretly';

  @override
  String get desktopRoomsNoneHintDot => 'Crie uma sala no telemóvel — vai aparecer aqui sozinha.';

  @override
  String get desktopSplashLoading => 'A carregar o perfil…';

  @override
  String get desktopStartupFailedTitle => 'Não foi possível iniciar o Secretly';

  @override
  String get desktopStartupFailedBody => 'Tente novamente. Se voltar a acontecer, o registo de arranque ajudará a encontrar a causa.';

  @override
  String get desktopStartupSlowTitle => 'O arranque está a demorar mais do que o habitual';

  @override
  String get desktopStartupSlowBody => 'Pode continuar à espera ou recomeçar.';

  @override
  String get desktopStartupRetry => 'Tentar novamente';

  @override
  String get desktopStartupOpenLogs => 'Abrir pasta de registos';

  @override
  String get desktopOutgoingOnePhoto => 'Foto';

  @override
  String get desktopOutgoingOneVideo => 'Vídeo';

  @override
  String get desktopOutgoingOneAudio => 'Áudio';

  @override
  String get desktopOutgoingOneFile => 'Ficheiro';

  @override
  String get desktopMenuSettings => 'Definições…';

  @override
  String get desktopMenuEdit => 'Editar';

  @override
  String get desktopMenuUndo => 'Anular';

  @override
  String get desktopMenuRedo => 'Refazer';

  @override
  String get desktopMenuCut => 'Cortar';

  @override
  String get desktopMenuPaste => 'Colar';

  @override
  String get desktopMenuSelectAll => 'Selecionar tudo';

  @override
  String get desktopMenuView => 'Visualização';

  @override
  String get desktopMenuWindow => 'Janela';

  @override
  String get desktopMenuHelp => 'Ajuda';

  @override
  String get desktopMenuWebsite => 'Site do Secretly';

  @override
  String get desktopContactsAddHint => 'ID do Secretly ou link de convite';

  @override
  String get desktopContactsAdded => 'Contacto adicionado';

  @override
  String get desktopContactsRenamed => 'Nome guardado';

  @override
  String get desktopMenuCheckUpdates => 'Procurar atualizações…';

  @override
  String get desktopNotifBlockedTitle => 'O sistema não mostra as notificações do Secretly';

  @override
  String get desktopNotifBlockedBody => 'Os botões abaixo continuam a funcionar, mas nada será mostrado: o sistema está a bloquear as notificações desta aplicação. A janela está muitas vezes oculta, e uma notificação é a única forma de saber de uma nova mensagem.';

  @override
  String get desktopNotifBlockedAction => 'Abrir Definições do Sistema';

  @override
  String get backupPwRequirements => 'Pelo menos 8 caracteres ASCII, uma letra maiúscula e um caractere especial. Sem espaços no início ou no fim.';

  @override
  String backupPwTooShort(int count) {
    return 'A palavra-passe deve ter pelo menos $count caracteres.';
  }

  @override
  String backupPwTooLong(int count) {
    return 'A palavra-passe não pode ter mais de $count caracteres.';
  }

  @override
  String get backupPwNonAscii => 'Use apenas letras latinas, dígitos e símbolos ASCII.';

  @override
  String get backupPwOuterSpace => 'Remova os espaços no início ou no fim da palavra-passe.';

  @override
  String get backupPwNeedUpper => 'Adicione pelo menos uma letra maiúscula A-Z.';

  @override
  String get backupPwNeedSpecial => 'Adicione pelo menos um caractere especial, por exemplo !, # ou ?.';

  @override
  String get desktopAuthGateTitle => 'O Secretly neste computador';

  @override
  String get desktopAuthGateSubtitle => 'Escolha como entrar';

  @override
  String get desktopAuthPhoneTitle => 'Entrar com o telemóvel';

  @override
  String get desktopAuthPhoneBody => 'Se o Secretly já estiver no telemóvel. As conversas e os contactos passam para cá.';

  @override
  String get desktopAuthCreateTitle => 'Criar uma conta nova';

  @override
  String get desktopAuthCreateBody => 'Uma conta apenas neste computador. A subscrição só pode ser feita na aplicação do telemóvel.';

  @override
  String get desktopAuthRestoreTitle => 'Restaurar';

  @override
  String get desktopAuthRestoreBody => 'A partir de um kit de recuperação ou de uma cópia no servidor.';

  @override
  String get desktopAuthBack => 'Voltar';

  @override
  String get desktopAuthNameTitle => 'Como se chama?';

  @override
  String get desktopAuthNameBody => 'As pessoas a quem escrever verão este nome. Pode alterá-lo quando quiser.';

  @override
  String get desktopAuthCreating => 'A criar a conta…';

  @override
  String desktopAuthCreateFailed(Object error) {
    return 'Não foi possível criar a conta: $error';
  }

  @override
  String get desktopAuthCheckClock => 'Verifique o relógio do computador: se estiver desacertado, o servidor rejeita o pedido.';

  @override
  String get desktopAuthKitTitle => 'Guarde o seu kit de recuperação';

  @override
  String get desktopAuthKitBody => 'É a única forma de recuperar a conta se o computador avariar ou se perder. O Secretly não tem e-mail nem número de telefone: sem o kit ninguém consegue restaurar a conta, nós incluídos.';

  @override
  String get desktopAuthKitAction => 'Criar o kit de recuperação';

  @override
  String get desktopAuthKitSaved => 'Kit guardado. Já é possível restaurar a conta.';

  @override
  String get desktopAuthContinue => 'Continuar';

  @override
  String get desktopAuthKitOptionTitle => 'Tenho um kit de recuperação';

  @override
  String get desktopAuthKitOptionBody => 'O caminho mais simples: o kit já contém o seu Secretly ID.';

  @override
  String get desktopAuthKitPasteHint => 'Cole o conteúdo do kit';

  @override
  String get desktopAuthServerOptionTitle => 'Cópia no servidor';

  @override
  String get desktopAuthServerOptionBody => 'Vai precisar do seu Secretly ID e da palavra-passe da cópia.';

  @override
  String get desktopAuthRestoring => 'A restaurar…';

  @override
  String desktopAuthRestoreFailed(Object error) {
    return 'Não foi possível restaurar: $error';
  }

  @override
  String get desktopAuthBackupNotFound => 'Não existe cópia no servidor para este Secretly ID.';

  @override
  String get desktopGeneralLaunchAtLogin => 'Abrir ao iniciar sessão';

  @override
  String get desktopGeneralLaunchAtLoginOn => 'O Secretly abre sozinho e continua a receber mensagens';

  @override
  String get desktopGeneralLaunchAtLoginOff => 'Enquanto o Secretly não estiver a correr, as mensagens não chegam a este computador';

  @override
  String get desktopGeneralLaunchNeedsApproval => 'O arranque automático está desativado nas Definições do Sistema, em «Itens de início»';

  @override
  String get desktopA11yStatusSending => 'Enviando';

  @override
  String get desktopA11yStatusScheduled => 'Agendado';

  @override
  String get desktopA11yStatusSent => 'Enviado';

  @override
  String get desktopA11yStatusDelivered => 'Entregue';

  @override
  String get desktopA11yStatusRead => 'Lido';

  @override
  String get desktopA11yStatusFailed => 'Não enviado';

  @override
  String get desktopA11yVoiceProgress => 'Reprodução da mensagem de voz';

  @override
  String get desktopViewerPagePrev => 'Página anterior';

  @override
  String get desktopViewerPageNext => 'Página seguinte';

  @override
  String get desktopReactionsMore => 'Mais emojis';

  @override
  String get desktopReactionsCollapse => 'Recolher';

  @override
  String get desktopThreadScrollToBottom => 'Ir para as mensagens mais recentes';

  @override
  String get desktopViewerPrev => 'Anterior';

  @override
  String get desktopViewerNext => 'Seguinte';

  @override
  String get desktopA11yPlay => 'Reproduzir';

  @override
  String get desktopA11yPause => 'Pausa';

  @override
  String get desktopA11yAudioProgress => 'Reprodução';

  @override
  String get desktopPlayerClose => 'Fechar leitor';

  @override
  String get desktopPlayerOpenSource => 'Ir para a mensagem';

  @override
  String desktopPlayerNowPlaying(String title) {
    return 'A tocar: $title';
  }

  @override
  String get desktopPlayerPrevious => 'Anterior';

  @override
  String get desktopPlayerNext => 'Seguinte';

  @override
  String get desktopPlayerMore => 'Mais nesta conversa';

  @override
  String get desktopPlayerSpeed => 'Velocidade de reprodução';

  @override
  String get desktopPlayerSpeedNormal => 'Normal';

  @override
  String get desktopPlayerVolume => 'Volume';

  @override
  String get desktopUpdateNow => 'Atualizar';

  @override
  String desktopUpdateAvailable(String version) {
    return 'Versão $version disponível';
  }

  @override
  String desktopUpdateDownloading(int percent) {
    return 'A transferir $percent%';
  }

  @override
  String get desktopUpdateVerifying => 'A verificar…';

  @override
  String get desktopUpdateInstalling => 'A instalar…';

  @override
  String get desktopUpdateManual => 'Transferir do site';

  @override
  String get desktopUpdateFailedHint => 'Não foi possível instalar a atualização automaticamente. O instalador está no nosso site.';

  @override
  String get desktopCallExpand => 'Expandir a chamada';

  @override
  String get desktopCallMinimiseHint => 'Minimizar para uma minijanela';

  @override
  String get desktopCallOpenChat => 'Minimizar a chamada e abrir a conversa';

  @override
  String get desktopCallScreenShareFailed => 'Não foi possível partilhar o ecrã';

  @override
  String get desktopCallScreenShareFailedMac => 'Não foi possível partilhar o ecrã. Permita que o Secretly grave o ecrã: Definições do Sistema → Privacidade e segurança → Gravação do ecrã';

  @override
  String get desktopCallMediaCameraUnavailable => 'A câmara não está disponível: outra app está a usá-la ou falta a permissão nas definições do sistema';

  @override
  String get desktopCallMediaMicUnavailable => 'O microfone não está disponível: verifique a permissão nas definições do sistema';

  @override
  String get desktopCallMediaScreenStopped => 'A partilha de ecrã parou';

  @override
  String desktopCallMediaProblem(String detail) {
    return 'Problema de áudio ou vídeo: $detail';
  }

  @override
  String desktopCallEndedAfter(String duration) {
    return 'Chamada terminada · $duration';
  }

  @override
  String desktopCallDirectWith(String name) {
    return 'Em chamada · $name';
  }

  @override
  String get desktopCallLeaveFailed => 'Não foi possível sair da chamada: o servidor não respondeu. Tente novamente.';

  @override
  String get desktopCallRemoveParticipant => 'Remover da chamada';

  @override
  String desktopCallRemoveParticipantTitle(String name) {
    return 'Remover $name da chamada?';
  }

  @override
  String get desktopCallRemoveParticipantBody => 'A pessoa sai da chamada. Pode voltar se entrar de novo.';

  @override
  String get desktopCallRemoveFailed => 'Não foi possível remover da chamada';

  @override
  String get desktopCallLeaveTitle => 'Sair da chamada?';

  @override
  String get desktopCallEndForAll => 'Terminar a chamada para todos';

  @override
  String get desktopCallEndForAllHint => 'Os outros participantes também saem da chamada.';

  @override
  String get desktopCallEndForAllFailed => 'Não foi possível terminar a chamada para todos';

  @override
  String get desktopCallToggleFailed => 'Não foi possível alternar: o servidor não respondeu. Tente novamente.';

  @override
  String get desktopDiagTitle => 'Diagnóstico de entrega';

  @override
  String get desktopDiagHint => 'O que verificar quando as mensagens não chegam e o que nos enviar';

  @override
  String get desktopDiagQueues => 'FILAS';

  @override
  String get desktopDiagOutbox => 'A aguardar envio';

  @override
  String get desktopDiagStuck => 'Presos à chegada';

  @override
  String get desktopDiagReceipts => 'Confirmações em fila';

  @override
  String get desktopDiagNothingStuck => 'Nada está preso';

  @override
  String get desktopDiagConditions => 'CONDIÇÕES DE ENTREGA';

  @override
  String get desktopDiagClockOk => 'O relógio do computador coincide com o servidor';

  @override
  String desktopDiagClockSkew(Object delta) {
    return 'O relógio do computador está desviado $delta — o servidor pode recusar';
  }

  @override
  String get desktopDiagCopy => 'Copiar para o suporte';

  @override
  String get desktopAppearanceTextSize => 'Tamanho do texto';

  @override
  String get desktopThreadGoToDate => 'Ir para a data';

  @override
  String get desktopHotkeyGlobalShow => 'Mostrar o Secretly a partir de qualquer lado';

  @override
  String get desktopHotkeyGlobalHint => 'Desativado por omissão: o atalho é do sistema e seria retirado a outra aplicação';

  @override
  String get desktopHotkeyGlobalTaken => 'Outra aplicação já usa este atalho';

  @override
  String get desktopTrayOpen => 'Abrir o Secretly';

  @override
  String desktopTrayUnread(int count) {
    return '$count por ler';
  }

  @override
  String get desktopTrayMute => 'Silenciar notificações';

  @override
  String get desktopTrayMuteHour => 'Durante 1 hora';

  @override
  String get desktopTrayMuteEightHours => 'Durante 8 horas';

  @override
  String get desktopTrayMuteForever => 'Até eu as voltar a ativar';

  @override
  String get desktopTrayUnmute => 'Voltar a ativar notificações';

  @override
  String desktopTrayMutedUntil(String time) {
    return 'Silenciado até às $time';
  }

  @override
  String get desktopTrayQuit => 'Sair do Secretly';

  @override
  String get desktopTrayHintTitle => 'O Secretly continua a funcionar em segundo plano';

  @override
  String get desktopTrayHintBody => 'As mensagens e chamadas continuarão a chegar. O ícone está junto ao relógio — fixe-o para o manter visível.';

  @override
  String get desktopDevicesMicrophone => 'Microfone';

  @override
  String get desktopDevicesSpeakers => 'Altifalantes e auscultadores';

  @override
  String get desktopDevicesNoSpeakers => 'Nenhum altifalante ou auscultador encontrado';

  @override
  String get desktopDevicesCamera => 'Câmara';

  @override
  String get desktopCallsSystemTitle => 'Sistema';

  @override
  String get desktopCallsSystemSound => 'Definições de som do sistema';

  @override
  String get desktopCallsSystemSoundHint => 'Volume, dispositivo predefinido e acesso ao microfone';

  @override
  String get desktopCallsOpenSystem => 'Abrir';

  @override
  String get desktopMicLevel => 'Nível do microfone';

  @override
  String get desktopMicLevelHint => 'Diga algo — a barra deve mexer-se. O microfone só está ligado enquanto esta secção está aberta, e o som não vai para lado nenhum.';

  @override
  String get desktopMicNeedsAccess => 'A aplicação ainda não tem permissão para usar o microfone.';

  @override
  String get desktopMicAllow => 'Permitir';

  @override
  String get desktopMicNoAccess => 'Sem acesso ao microfone. Permita-o nas definições do sistema.';

  @override
  String get desktopMicOpenFailed => 'Não foi possível abrir o microfone. Talvez outra aplicação o esteja a usar ou o acesso esteja bloqueado.';

  @override
  String get desktopMicSystemFallback => 'Não foi possível abrir o microfone escolhido para o teste — mostramos o microfone do sistema.';

  @override
  String get desktopMediaOpenPrivacy => 'Abrir definições';

  @override
  String get desktopMicTest => 'Testar o microfone';

  @override
  String get desktopMicTestHint => 'Grava 5 segundos e reprodu-los nos altifalantes escolhidos.';

  @override
  String get desktopMediaCheck => 'Testar';

  @override
  String get desktopMediaCheckStop => 'Parar';

  @override
  String desktopMicTestRecording(int seconds) {
    return 'A gravar — fale… $seconds s';
  }

  @override
  String get desktopMicTestPlaying => 'A reproduzir a gravação…';

  @override
  String get desktopMediaPlaybackFailed => 'Não foi possível reproduzir o som.';

  @override
  String get desktopMediaPlaybackSystemOnly => 'O som foi reproduzido no dispositivo predefinido do sistema: não foi possível abrir o escolhido para o teste.';

  @override
  String get desktopMediaBusyInCall => 'Está a decorrer uma chamada — os testes estão desligados para não a perturbar.';

  @override
  String get desktopSpeakerTest => 'Testar os altifalantes';

  @override
  String get desktopSpeakerTestHint => 'Um toque curto no dispositivo escolhido.';

  @override
  String get desktopSpeakerTestPlaying => 'A tocar…';

  @override
  String get desktopCameraPreview => 'Testar a câmara';

  @override
  String get desktopCameraPreviewHint => 'A câmara só liga enquanto a pré-visualização está visível.';

  @override
  String get desktopCameraPreviewShow => 'Mostrar';

  @override
  String get desktopCameraPreviewHide => 'Ocultar';

  @override
  String get desktopCameraPreviewFailed => 'Não foi possível ligar a câmara. Talvez outra aplicação a esteja a usar ou o acesso esteja bloqueado.';

  @override
  String get desktopCameraMirror => 'Espelhar o meu vídeo';

  @override
  String get desktopCameraMirrorHint => 'Só no seu ecrã, como num espelho. Os outros veem-no como habitualmente.';

  @override
  String get desktopRingtoneTitle => 'Toque de chamada';

  @override
  String get desktopRingtoneVolume => 'Volume';

  @override
  String get desktopRingtoneVolumeHint => 'O volume do toque das chamadas recebidas neste computador.';

  @override
  String get desktopRingtoneListen => 'Ouvir';

  @override
  String get desktopRingtoneSilent => 'Sem som — só a janela avisará da chamada.';

  @override
  String get desktopRoomEditTitle => 'Editar grupo';

  @override
  String get desktopRoomEditName => 'Nome';

  @override
  String get desktopRoomEditNameHint => 'Nome do grupo';

  @override
  String get desktopRoomEditNameEmpty => 'Introduza um nome';

  @override
  String get desktopRoomEditDescription => 'Descrição';

  @override
  String get desktopRoomEditDescriptionHint => 'Sobre o que é este grupo';

  @override
  String get desktopRoomEditPhotoChoose => 'Escolher foto…';

  @override
  String get desktopRoomEditPhotoRemove => 'Remover foto';

  @override
  String get desktopRoomEditSaved => 'Grupo atualizado';

  @override
  String get desktopRoomPermissionsMenu => 'Permissões';

  @override
  String get desktopRoomPermissionsTitle => 'Permissões dos membros';

  @override
  String get desktopRoomPermissionsSaved => 'Permissões guardadas';

  @override
  String get desktopRoomPermMembersSection => 'O que os membros podem fazer';

  @override
  String get desktopRoomPermSendText => 'Enviar mensagens';

  @override
  String get desktopRoomPermSendMedia => 'Enviar fotos, vídeos e ficheiros';

  @override
  String get desktopRoomPermPin => 'Fixar mensagens';

  @override
  String get desktopRoomPermAddMembers => 'Adicionar membros';

  @override
  String get desktopRoomAddMembers => 'Adicionar membros';

  @override
  String get desktopRoomAddMembersSearch => 'Nome ou Secretly ID';

  @override
  String get desktopRoomAddMembersAlready => 'Já está na sala';

  @override
  String get desktopRoomAddMembersNone => 'Ninguém encontrado';

  @override
  String get desktopRoomAddMembersNoContacts => 'Ainda não há contactos. Convide pessoas com uma ligação.';

  @override
  String desktopRoomAddMembersAction(int count) {
    return 'Adicionar $count';
  }

  @override
  String desktopRoomMembersAdded(int count) {
    return 'Membros adicionados: $count';
  }

  @override
  String get desktopRoomInviteLinksMenu => 'Ligações de convite';

  @override
  String get desktopRoomAuditLog => 'Ações recentes';

  @override
  String get desktopRoomAuditLogEmpty => 'Ainda não aconteceu nada';

  @override
  String get desktopRoomAuditLogHint => 'Entradas, saídas, funções e definições — como este computador as viu.';

  @override
  String get desktopRoomPermChangeInfo => 'Alterar nome, foto e descrição';

  @override
  String get desktopRoomPermChangeTag => 'Alterar a própria etiqueta';

  @override
  String get desktopRoomPermJoinSection => 'Adesão';

  @override
  String get desktopRoomPermApproval => 'Adesão só após aprovação';

  @override
  String get desktopRoomPermHistory => 'Histórico para novos membros';

  @override
  String get desktopRoomPermHistoryHint => 'Os novos membros veem as mensagens enviadas antes de entrarem';

  @override
  String get desktopRoomPermReactions => 'Reações';

  @override
  String get desktopRoomReactionsAll => 'Todas';

  @override
  String get desktopRoomReactionsSome => 'Selecionadas';

  @override
  String get desktopRoomReactionsNone => 'Nenhuma';

  @override
  String get desktopRoomPermSlowMode => 'Modo lento';

  @override
  String get desktopRoomPermSlowModeHint => 'Com que frequência cada membro pode enviar uma mensagem';

  @override
  String get desktopRoomSlowOff => 'Desligado';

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
  String get desktopRoomDeleteTitle => 'Eliminar o grupo para todos?';

  @override
  String desktopRoomDeleteBody(String title) {
    return '«$title» desaparecerá para todos os membros com as mensagens. Não é possível anular.';
  }

  @override
  String get desktopRoomDeleted => 'Grupo eliminado';

  @override
  String get desktopRoomOwnerLeaveTitle => 'É o proprietário do grupo';

  @override
  String get desktopRoomOwnerLeaveBody => 'Antes de sair, passe o grupo a outro membro — ou elimine-o para todos.';

  @override
  String get desktopRoomOwnerLeaveNoMembers => 'Não há mais ninguém no grupo — só pode ser eliminado.';

  @override
  String get desktopRoomOwnerLeaveTransfer => 'Passar e sair';

  @override
  String get desktopComposerSendHintShift => 'Enviar · Shift+Enter\nBotão direito para enviar mais tarde';

  @override
  String get desktopWallpaperUseDefault => 'Como nas definições';

  @override
  String get desktopWallpaperClassic => 'Clássico';

  @override
  String get desktopWallpaperStandard => 'Padrão';

  @override
  String desktopWallpaperProfilePhoto(int n) {
    return 'Foto $n';
  }

  @override
  String get desktopChatWallpaperTitle => 'Fundo da conversa';

  @override
  String get desktopChatWallpaperMenu => 'Fundo da conversa…';

  @override
  String get desktopChatWallpaperSaved => 'Fundo guardado para esta conversa';

  @override
  String get desktopWallpaperPremiumOnly => 'Este fundo faz parte do Premium — a subscrição gere-se na app do telemóvel';

  @override
  String get desktopGeneralStartMinimized => 'Iniciar minimizado';

  @override
  String get desktopGeneralStartMinimizedHint => 'Ao iniciar sessão, a janela não abre — o Secretly espera na bandeja';

  @override
  String get desktopGeneralCloseToTray => 'Fechar para a bandeja';

  @override
  String get desktopGeneralCloseToTrayOn => 'O X esconde a janela — as mensagens e chamadas continuam a chegar';

  @override
  String get desktopGeneralCloseToTrayOff => 'O X fecha o Secretly — nada chega até voltar a abri-lo';

  @override
  String get desktopGeneralLaunchNeedsApprovalWindows => 'O arranque está desativado no Gestor de tarefas → Aplicações de arranque — ative o Secretly lá';

  @override
  String get desktopSupportAttachLog => 'Anexar registo';

  @override
  String get desktopSupportLogEmpty => 'O registo ainda está vazio';

  @override
  String get desktopDevicesAddComputerTitle => 'Outro computador';

  @override
  String get desktopDevicesAddComputerHint => 'Os computadores ligam-se a partir do telemóvel. Instale o Secretly no outro computador e escolha lá «Entrar com o telemóvel»; depois, no telemóvel, abra Configurações → Dispositivos → «Conectar dispositivo» e leia o código QR que esse computador mostra.';

  @override
  String get desktopSettingsSignOutBodyOnlyDevice => 'Este computador é o único dispositivo com esta conta. Depois de terminar a sessão, a conta só pode ser recuperada com o kit de recuperação — sem ele ninguém a consegue restaurar, nem nós. Confirme primeiro que o kit está guardado.';

  @override
  String get desktopSettingsSignOutBodyUnknown => 'Deste computador serão removidas as conversas, as chaves e a cache. Se a conta estiver também noutro dispositivo, continua lá. Se este computador for o seu único dispositivo, a conta só poderá ser recuperada com o kit de recuperação.';

  @override
  String desktopPairingRetryIn(Object seconds) {
    return 'Nova tentativa dentro de $seconds s';
  }

  @override
  String get desktopKitReadyTitle => 'O seu kit de recuperação está pronto';

  @override
  String get desktopKitReadyBody => 'Guarde-o fora deste computador — numa pen USB, num gestor de palavras-passe ou em papel. O kit com a sua palavra-passe abre a conta, por isso guarde-os separadamente.';

  @override
  String get desktopKitSaveToFile => 'Guardar num ficheiro…';

  @override
  String get desktopKitSaveDialogTitle => 'Guardar o kit de recuperação';

  @override
  String desktopKitSavedTo(Object path) {
    return 'Guardado no ficheiro: $path';
  }

  @override
  String desktopKitSaveFailed(Object error) {
    return 'Não foi possível guardar o ficheiro: $error';
  }

  @override
  String get desktopKitShowQr => 'Mostrar o código QR e o texto';

  @override
  String get desktopKitSavedElsewhere => 'Guardado de outra forma';

  @override
  String get desktopKitConfirmTitle => 'O kit está mesmo guardado?';

  @override
  String get desktopKitConfirmBody => 'Confirme apenas se copiou o texto do kit ou fotografou o seu código QR e o guardou num local seguro fora deste computador. Sem o kit a conta não pode ser restaurada.';

  @override
  String get desktopKitConfirmYes => 'Sim, está guardado';

  @override
  String get desktopAuthKitConfirmed => 'Confirmou que o kit está guardado num local seguro. Com ele a conta pode ser recuperada.';

  @override
  String get desktopAboutSourceCode => 'Código-fonte';

  @override
  String desktopAboutLicenseLine(Object url) {
    return 'Licença: GNU AGPL-3.0. Código-fonte: $url';
  }

  @override
  String get desktopProfileLinkTitle => 'Abrir esta conversa?';

  @override
  String desktopProfileLinkBody(String name, String id) {
    return 'O link leva a uma conversa. Contacto: $name ($id).';
  }

  @override
  String desktopProfileLinkBodyUnknown(String id) {
    return 'O link leva a uma conversa com o perfil $id.';
  }

  @override
  String get desktopProfileLinkOpen => 'Abrir conversa';

  @override
  String desktopUpdateAttemptFailed(String reason) {
    return 'A atualização não foi instalada: $reason';
  }

  @override
  String get desktopUpdateFailureDownload => 'não foi possível transferir o ficheiro';

  @override
  String get desktopUpdateFailureVerification => 'o ficheiro transferido não passou na verificação e foi eliminado sem ser executado';

  @override
  String get desktopUpdateFailureLaunch => 'o instalador não arrancou';

  @override
  String get desktopUpdateFailureNotInstalled => 'depois do instalador continua a funcionar a versão anterior';

  @override
  String get desktopUpdateRetry => 'Tentar novamente';

  @override
  String get desktopRestoreTakeOverTitle => 'Este computador passará a ser o dispositivo que fez a cópia';

  @override
  String get desktopRestoreTakeOverBody => 'A cópia foi feita por outro dispositivo — por exemplo, o seu telemóvel. Depois do restauro, este computador ocupa o lugar dele. Se esse dispositivo ainda estiver em uso, as mensagens chegarão só a um dos dois, e o outro pode deixar de desencriptar as conversas ou perder a ligação ao servidor. Restaure assim só se esse dispositivo já não existir. Para usar o computador junto com o telemóvel, volte atrás e associe-o com um código QR.';

  @override
  String get desktopRestoreTakeOverConfirm => 'Restaurar mesmo assim';

  @override
  String get desktopServerBackupReplaceTitle => 'Substituir a cópia no servidor?';

  @override
  String get desktopServerBackupReplaceBody => 'O servidor guarda uma cópia por conta. Uma cópia deste computador substitui a que foi feita pelo seu telemóvel ou por outro dispositivo, e a anterior não poderá ser recuperada. Terá apenas o histórico que existe neste computador.';

  @override
  String get desktopServerBackupReplaceConfirm => 'Substituir';

  @override
  String get desktopBackupAutoPasswordMissing => 'não foi definida a palavra-passe da cópia';

  @override
  String get desktopBackupAutoPasswordWeak => 'a palavra-passe da cópia já não cumpre os requisitos';

  @override
  String get desktopBackupSetPassword => 'Definir a palavra-passe da cópia';

  @override
  String get desktopSupportLogConfirmTitle => 'Anexar o registo?';

  @override
  String desktopSupportLogConfirmBody(String size) {
    return '$size de registos de serviço da aplicação dos últimos dias. Veja o que contém antes de anexar: o registo vai para o suporte juntamente com a sua mensagem.';
  }

  @override
  String get desktopSupportLogView => 'Ver';

  @override
  String get desktopSupportLogAttachConfirm => 'Anexar';

  @override
  String get desktopSupportLogViewTitle => 'O que contém o registo';

  @override
  String get desktopDevicesEndNotConfirmed => 'o servidor não o confirmou. Tente mais tarde.';

  @override
  String get desktopPrivacyScreenCaptureTitle => 'Proteção contra capturas de ecrã';

  @override
  String get desktopPrivacyScreenCaptureSwitch => 'Ocultar as janelas do Secretly em capturas e gravações de ecrã';

  @override
  String get desktopPrivacyScreenCaptureHint => 'Capturas, gravações e partilha de ecrã — incluindo a sua própria partilha em chamadas — não mostrarão o conteúdo das janelas do Secretly. Não impede que alguém fotografe o ecrã, e algumas ferramentas de captura ou versões do sistema podem não o respeitar.';

  @override
  String get desktopPrivacyScreenCaptureFailed => 'O sistema não aceitou a proteção contra capturas de ecrã.';

  @override
  String get desktopSoundMessagesTitle => 'Som das mensagens';

  @override
  String get desktopSoundMessagesHint => 'Toca com as notificações de mensagens neste computador.';

  @override
  String get desktopSoundMutedNote => 'O som está desligado acima — o som escolhido não tocará.';

  @override
  String get desktopSoundInChatTitle => 'Som na conversa aberta';

  @override
  String get desktopSoundInChatSwitch => 'Novas mensagens na conversa aberta';

  @override
  String get desktopSoundInChatHint => 'Um som discreto em vez de uma notificação enquanto a conversa está aberta na janela ativa.';

  @override
  String get desktopSoundNameBubble => 'Bolha';

  @override
  String get desktopSoundNameBubbles => 'Bolhas';

  @override
  String get desktopSoundNameDrip => 'Gotejar';

  @override
  String get desktopSoundNamePing => 'Ping';

  @override
  String get desktopSoundNameSplash => 'Salpico';

  @override
  String get desktopSoundNameDrop => 'Gota';

  @override
  String get desktopSoundNameTone => 'Tom';

  @override
  String get desktopSoundNameKey => 'Tecla';

  @override
  String get desktopSoundNameClick => 'Clique';

  @override
  String get desktopSoundNameSwitch => 'Interruptor';

  @override
  String get desktopSoundNameMelody => 'Melodia';

  @override
  String get desktopSoundNamePulse => 'Pulso';

  @override
  String get desktopSoundNameDefault => 'Predefinido';

  @override
  String get roomCallE2eeOn => 'Encriptação ponto a ponto';

  @override
  String get roomCallE2eeOnHint => 'Só os participantes podem ouvir e ver esta chamada — o nosso servidor não.';

  @override
  String get roomCallE2eeConnecting => 'A configurar a encriptação…';

  @override
  String get roomCallE2eeFailed => 'Não foi possível ativar a encriptação. Este dispositivo não pode entrar na chamada.';

  @override
  String get roomCallE2eeUnsupported => 'As chamadas de grupo encriptadas ainda não estão disponíveis neste dispositivo.';

  @override
  String get roomCallE2eeWaitingKey => 'À espera da chave';

  @override
  String get roomCallE2eeFailing => 'Não é possível desencriptar — talvez uma versão antiga';

  @override
  String roomCallE2eeUnknownParticipants(int count) {
    return 'Participantes desconhecidos sem áudio: $count';
  }

  @override
  String get roomCallOpenBanner => 'Sem encriptação ponto a ponto — o nosso servidor pode ver e ouvir esta chamada';

  @override
  String get roomCallJoinOpenTitle => 'Entrar numa chamada sem encriptação?';

  @override
  String get roomCallJoinOpenBody => 'Esta chamada não tem encriptação ponto a ponto: foi iniciada numa versão antiga do Secretly. O nosso servidor pode vê-la e ouvi-la.';

  @override
  String get roomCallJoinOpenAction => 'Entrar mesmo assim';

  @override
  String get roomCallStartChoiceTitle => 'Iniciar uma chamada encriptada?';

  @override
  String roomCallStartChoiceBody(String names) {
    return 'Versão antiga do Secretly — não vão conseguir entrar: $names.';
  }

  @override
  String get roomCallStartChoiceNotify => 'Avisar no chat para atualizarem';

  @override
  String get roomCallStartEncrypted => 'Iniciar encriptada';

  @override
  String get roomCallStartOpen => 'Iniciar sem encriptação';

  @override
  String get roomCallUpdateNotice => 'Está a decorrer uma chamada encriptada. Atualize o Secretly para entrar.';

  @override
  String get roomCallE2eeScreenShareIos => 'A partilha de ecrã a partir do iPhone ainda não está disponível em chamadas encriptadas';

  @override
  String get roomCallFull => 'A chamada encriptada está cheia';

  @override
  String get roomPrivateTopicNew => 'Novo tópico';

  @override
  String get roomPrivateTopicOpen => 'Aberto';

  @override
  String get roomPrivateTopicOpenHint => 'Todos na sala veem';

  @override
  String get roomPrivateTopicClosed => 'Privado';

  @override
  String get roomPrivateTopicClosedHint => 'Só convidados. Os outros não saberão que existe';

  @override
  String get roomPrivateTopicTitleHint => 'Nome do tópico';

  @override
  String get roomPrivateTopicMembers => 'Quem convidar';

  @override
  String get roomPrivateTopicOnlyYou => 'Só você por enquanto — dá para adicionar pessoas depois';

  @override
  String get roomPrivateTopicCreate => 'Criar';

  @override
  String get roomPrivateTopicFailed => 'Não foi possível criar o tópico privado';

  @override
  String roomPrivateTopicLimit(int count) {
    return 'Limite de tópicos privados atingido: $count';
  }

  @override
  String get roomPrivateTopicLabel => 'Tópico privado';

  @override
  String roomPrivateTopicInRoom(String room) {
    return 'Tópico privado · $room';
  }

  @override
  String get roomPrivateTopicAllowMembers => 'Criar tópicos privados';

  @override
  String get spaceGateEnterCode => 'Introduza o seu código';

  @override
  String get spaceGateWrongCode => 'O código não corresponde. Tente novamente.';

  @override
  String spaceGateWaitSeconds(int seconds) {
    return 'Aguarde $seconds s';
  }

  @override
  String get spaceGateUnlock => 'Desbloquear';

  @override
  String get spaceGateUseBiometrics => 'Usar biometria';

  @override
  String get spaceGateBiometricReason => 'Desbloqueie o Secretly';

  @override
  String get duressSetupTitle => 'Código de coação';

  @override
  String get duressSetupDescription => 'Este código abre um perfil separado e vazio em vez do seu. Tem de ser diferente do seu código verdadeiro. Quem o vir introduzi-lo vê uma aplicação de mensagens acabada de instalar.';

  @override
  String get duressSectionTitle => 'Código de coação';

  @override
  String get duressSectionSubtitleSet => 'Configurado. Um segundo código abre um perfil separado e vazio.';

  @override
  String get duressSectionSubtitleUnset => 'Um segundo código que abre um perfil separado e vazio em vez do seu.';

  @override
  String get duressSectionChange => 'Alterar';

  @override
  String get duressSectionSetUp => 'Configurar';

  @override
  String get duressWipeMainTitle => 'Apagar o perfil principal quando o código for introduzido';

  @override
  String get duressWipeMainSubtitle => 'Irreversível. A recuperação só é possível a partir de um Recovery Kit ou de uma cópia de segurança.';

  @override
  String get duressRemoveCode => 'Remover o código de coação';

  @override
  String duressWipeAfterAttemptsTitle(int attempts) {
    return 'Apagar tudo após $attempts tentativas falhadas';
  }

  @override
  String get duressWipeAfterAttemptsSubtitle => 'Ambos os perfis e o próprio bloqueio. Após 3 tentativas falhadas já se aplica um atraso.';

  @override
  String get duressSectionFootnote => 'Protege numa inspeção do tipo «mostra-me o teu telefone», mas não numa análise forense do dispositivo. A biometria abre sempre o perfil principal. Para voltar a ele a partir do perfil-engodo, feche a app e introduza o seu código real.';

  @override
  String get duressSaveFailed => 'Não foi possível guardar.';

  @override
  String get netSettingsImportNoNewMessages => 'Não há mensagens novas para este dispositivo.';

  @override
  String netSettingsImportReceived(int count) {
    return 'Mensagens recebidas: $count';
  }

  @override
  String get netSettingsImportNotEnvelopeFile => 'Este não é um ficheiro de mensagens do Secretly ou foi alterado.';

  @override
  String get netSettingsImportCouldNotOpen => 'Não foi possível abrir o ficheiro.';

  @override
  String get netSettingsImportCouldNotRead => 'Não foi possível ler o ficheiro. Abra-o no Secretly: Configurações → Sem internet → «Abrir um ficheiro de mensagens».';

  @override
  String get netSettingsPathDirect => 'Direto';

  @override
  String get netSettingsPathFallback => 'Por endereço alternativo';

  @override
  String get netSettingsPathMirror => 'Através de um espelho';

  @override
  String get netSettingsPathCdn => 'Através de CDN';

  @override
  String get netSettingsPathProxy => 'Através de proxy';

  @override
  String get netSettingsPathSocks => 'Através de SOCKS';

  @override
  String get netSettingsPathTor => 'Através de Tor';

  @override
  String get netSettingsProxyHostError => 'Introduza um nome de servidor, por exemplo proxy.example.org';

  @override
  String get netSettingsSocksAddressError => 'Introduza um endereço como 127.0.0.1:9050';

  @override
  String get netSettingsNoContactsYet => 'Ainda não há contatos.';

  @override
  String get netSettingsPickRecipientTitle => 'Para quem é o ficheiro';

  @override
  String get netSettingsNothingToCarry => 'Não há nada para levar a este contato da última semana.';

  @override
  String get netSettingsCouldNotCreateFile => 'Não foi possível criar o ficheiro.';

  @override
  String get netSettingsTitle => 'Rede';

  @override
  String get netSettingsPathToServersTitle => 'Caminho para os servidores';

  @override
  String get netSettingsPathDirectOff => 'Direto. Os caminhos alternativos estão desativados ou indisponíveis.';

  @override
  String get netSettingsTryAlternativeTitle => 'Procurar caminhos alternativos';

  @override
  String get netSettingsTryAlternativeSubtitle => 'Quando o caminho direto está bloqueado, a app experimenta por si mesma endereços alternativos, espelhos e proxies. O conteúdo continua cifrado de ponta a ponta.';

  @override
  String get netSettingsVolunteerProxyTitle => 'Proxy de voluntário';

  @override
  String get netSettingsVolunteerProxyDescription => 'Um link como secretly://proxy#host. O proprietário do proxy não consegue ler o seu tráfego, mas vê que usa o Secretly.';

  @override
  String get netSettingsSocksTitle => 'SOCKS5 (por exemplo, Tor através do Orbot)';

  @override
  String get netSettingsSendWithoutNetworkTitle => 'Enviar sem rede';

  @override
  String get netSettingsSendWithoutNetworkSubtitle => 'Um ficheiro com as suas mensagens cifradas para um contato, da última semana. Entregue-o como quiser — pen USB, Bluetooth, outro mensageiro.';

  @override
  String get netSettingsOpenMessageFileTitle => 'Abrir um ficheiro de mensagens';

  @override
  String get netSettingsOpenMessageFileSubtitle => 'Um ficheiro .secretly de um contato. As mensagens para outros dispositivos e as que já tem são ignoradas.';

  @override
  String get netSettingsDeliveryReportsTitle => 'Relatórios de entrega anónimos';

  @override
  String get netSettingsDeliveryReportsSubtitle => 'Uma vez por dia: plataforma, tipo de rede, que caminho funcionou e quais falharam, país pelo idioma do sistema. Sem identificadores nem endereços.';

  @override
  String get netSettingsOrbotTitle => 'Através do Orbot (Tor)';

  @override
  String get netSettingsOrbotSubtitle => 'Preenche o endereço SOCKS do Orbot: 127.0.0.1:9050. Instale o Orbot e inicie-o; o Secretly não pode verificar se está a funcionar.';

  @override
  String get netSettingsOrbotDone => 'Endereço SOCKS definido para o Orbot. Inicie o Orbot e volte aqui.';

  @override
  String get netSettingsTorTitle => 'Tor como último recurso';

  @override
  String get netSettingsTorSubtitle => 'Mais lento e gasta mais bateria; só é usado quando todo o resto está bloqueado.';

  @override
  String get socialRecoveryGuardiansTitle => 'Guardiões';

  @override
  String get socialRecoveryEntryGuardiansSubtitle => 'Amigos que, juntos, podem recuperar o seu perfil se o telefone for perdido. Sozinho, nenhum deles consegue fazer nada.';

  @override
  String get socialRecoveryHelpSomeoneTitle => 'Ajudar alguém a recuperar';

  @override
  String get socialRecoveryHelpSomeoneSubtitle => 'Se for guardião de alguém.';

  @override
  String get socialRecoveryRecoverMineTitle => 'Recuperar o meu perfil';

  @override
  String get socialRecoveryRecoverMineSubtitle => 'Num telefone novo, com a ajuda dos seus guardiões.';

  @override
  String get socialRecoveryNeedTwoGuardians => 'Escolha pelo menos dois guardiões.';

  @override
  String get socialRecoverySendSharesFailed => 'Não foi possível enviar as partes. Verifique a sua ligação.';

  @override
  String get socialRecoveryOwnerIntro => 'O seu perfil é dividido em partes entre os guardiões. Para o recuperar precisa de tantos deles quantos escolher. Escolha pessoas cuja voz reconhece e com quem conferiu o código de segurança.';

  @override
  String get socialRecoveryIsSetUp => 'A recuperação está configurada';

  @override
  String get socialRecoveryWaitingConfirmations => 'À espera de confirmações';

  @override
  String socialRecoveryConfirmedProgress(int accepted, int total, int threshold) {
    return '$accepted de $total confirmaram. São necessários $threshold para recuperar.';
  }

  @override
  String get socialRecoveryGuardianHoldsPart => 'Guarda uma parte';

  @override
  String get socialRecoveryGuardianNotSent => 'Não enviado';

  @override
  String get socialRecoveryGuardianSentWaiting => 'Enviado, à espera';

  @override
  String socialRecoveryPickContacts(int max) {
    return 'Escolha de 2 a $max contatos';
  }

  @override
  String get socialRecoveryNoContactsYet => 'Ainda não há contatos.';

  @override
  String socialRecoveryThresholdLabel(int threshold, int total) {
    return 'Guardiões necessários para recuperar: $threshold de $total';
  }

  @override
  String get socialRecoveryThresholdWarning => 'Esse número de guardiões, agindo em conjunto, poderia recuperar o seu perfil sem você. Evite pessoas demasiado próximas entre si.';

  @override
  String get socialRecoverySendParts => 'Enviar as partes';

  @override
  String get socialRecoveryUpdateGuardians => 'Atualizar guardiões';

  @override
  String get socialRecoveryTurnOff => 'Desativar a recuperação';

  @override
  String get socialRecoveryCodeScanTitle => 'Código de recuperação';

  @override
  String get socialRecoveryNotRecoveryCode => 'Este não é um código de recuperação.';

  @override
  String get socialRecoveryNoCodeInClipboard => 'Não há nenhum código de recuperação na área de transferência.';

  @override
  String get socialRecoverySendFailed => 'Não foi possível enviar. Verifique a sua ligação.';

  @override
  String get socialRecoveryHelpRecoverTitle => 'Ajudar a recuperar';

  @override
  String get socialRecoveryNotGuardianYet => 'Ainda não é guardião de ninguém. Quando alguém o escolher, o nome dessa pessoa aparece aqui.';

  @override
  String get socialRecoveryWhoAreYouHelping => 'A quem está a ajudar';

  @override
  String socialRecoveryThresholdOfGuardians(int threshold, int guardians) {
    return 'São necessários $threshold de $guardians guardiões';
  }

  @override
  String get socialRecoveryScanCode => 'Digitalizar código';

  @override
  String get socialRecoveryPasteCode => 'Colar código';

  @override
  String get socialRecoveryCheckWordsByVoice => 'Confira as palavras por voz';

  @override
  String get socialRecoveryCheckWordsExplanation => 'Ligue à pessoa ou encontre-se com ela. Peça-lhe para ler as palavras do ecrã dela. Se alguma palavra não coincidir, ou se não tiver a certeza de que é ela, não envie. É assim que um atacante tomaria o perfil de outra pessoa.';

  @override
  String get socialRecoveryHeardWordsConfirm => 'Ouvi estas palavras desta pessoa';

  @override
  String get socialRecoverySent => 'Enviado';

  @override
  String get socialRecoverySendMyPart => 'Enviar a minha parte';

  @override
  String get socialRecoveryRecoverProfileTitle => 'Recuperar perfil';

  @override
  String get socialRecoveryRecoverIntro => 'Este telefone vai substituir o perfil agora aberto pelo seu perfil anterior. Os seus guardiões enviam as suas partes e, assim que forem suficientes, a app reinicia já com o seu perfil.';

  @override
  String get socialRecoveryShowCodeToGuardians => 'Mostrar o código aos guardiões';

  @override
  String get socialRecoveryShowCodeHint => 'Mostre o código a um guardião ou envie-o por escrito e depois leia-lhe estas palavras em voz alta.';

  @override
  String get socialRecoveryCopyCode => 'Copiar código';

  @override
  String get socialRecoveryWaitingGuardians => 'À espera dos guardiões';

  @override
  String socialRecoveryReceivedProgress(int received, int threshold) {
    return 'Recebidas $received de $threshold';
  }

  @override
  String get socialRecoveryPartDidNotFit => 'Uma das partes não encaixou. Peça a outro guardião.';

  @override
  String socialRecoveryAssembleFailed(String error) {
    return 'Não foi possível reconstruir o perfil ($error).';
  }

  @override
  String get socialRecoveryCancel => 'Cancelar';

  @override
  String get disappearingTitle => 'Mensagens temporárias';

  @override
  String disappearingSubtitleOn(Object duration) {
    return '$duration · para todos na conversa';
  }

  @override
  String get disappearingDialogHint => 'As mensagens são apagadas dos dispositivos de todos os participantes quando o tempo termina. Isto não protege contra capturas de ecrã nem contra dispositivos com uma versão antiga da app.';

  @override
  String get disappearingCustom => 'Personalizado…';

  @override
  String get disappearingCustomTitle => 'Tempo personalizado';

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
  String get disappearingUnitDays => 'dias';

  @override
  String get disappearingCustomInvalid => 'Introduza um número dentro do intervalo permitido';

  @override
  String disappearingBannerOn(Object duration) {
    return 'Mensagens temporárias: $duration';
  }

  @override
  String get disappearingPeerOutdated => 'O seu contacto tem uma versão antiga da app — do lado dele as mensagens não vão desaparecer.';

  @override
  String get disappearingOwnOutdated => 'Um dos seus dispositivos tem uma versão antiga da app — aí as mensagens não vão desaparecer.';

  @override
  String get disappearingSupportUnknown => 'Não foi possível verificar a versão da app do seu contacto.';

  @override
  String get disappearingChipTooltip => 'Mensagens temporárias — para todos na conversa';

  @override
  String get disappearingUpdated => 'O temporizador das mensagens temporárias foi alterado';

  @override
  String get disappearingSetFailed => 'Não foi possível alterar o temporizador';

  @override
  String get disappearingAdminOnly => 'Só o proprietário e os administradores podem alterar o temporizador';

  @override
  String get disappearingRoomOutdated => 'Alguns membros têm uma versão antiga da app — para eles as mensagens não vão desaparecer.';

  @override
  String get disappearingQuoteGone => 'A mensagem desapareceu';

  @override
  String get serverAuthAlertTitle => 'A resposta do servidor não passou na verificação';

  @override
  String get serverAuthAlertBody => 'Alguém entre si e o servidor Secretly pode estar a alterar os dados. As suas conversas existentes continuam protegidas e a funcionar. Novos contactos e dispositivos não serão aceites até isto passar. Experimente outra rede ou um proxy.';

  @override
  String get serverAuthAlertDismiss => 'Entendi';

  @override
  String get stickerPackAccessTitle => 'Quem pode adicionar este pacote';

  @override
  String get stickerPackAccessOpen => 'Aberto';

  @override
  String get stickerPackAccessOpenHint => 'Quem receber um sticker seu poderá adicionar o pacote inteiro. Nunca vai para o servidor.';

  @override
  String get stickerPackAccessClosed => 'Fechado';

  @override
  String get stickerPackAccessClosedHint => 'Só você terá o pacote. Verão os stickers que enviar, mas não poderão adicionar o pacote. Os stickers enviados ficam no dispositivo deles — isto não impede capturas de ecrã.';

  @override
  String get stickerPackClosedExistingNote => 'Quem já adicionou o pacote continua a tê-lo.';

  @override
  String get stickerPackClosedLabel => 'Pacote fechado';

  @override
  String get stickerPackClosedNote => 'O autor não permite adicionar este pacote';

  @override
  String get stickerCreateFromPhoto => 'De uma foto';

  @override
  String get stickerCreateTextOnly => 'Sticker de texto';

  @override
  String stickerCreateFailed(String error) {
    return 'Não foi possível criar o sticker: $error';
  }

  @override
  String stickerPackMissingNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam transferir $count stickers — o autor pode ter uma versão antiga da app',
      one: 'Falta transferir $count sticker — o autor pode ter uma versão antiga da app',
    );
    return '$_temp0';
  }

  @override
  String get stickerAddedToPack => 'Sticker adicionado ao pacote';

  @override
  String stickerSaveFailed(String error) {
    return 'Não foi possível guardar: $error';
  }

  @override
  String get stickerFavoritesPackTitle => 'Favoritos';

  @override
  String get stickerAddedToFavorites => 'Sticker adicionado aos favoritos';

  @override
  String get stickerAnimationUnavailable => 'A animação não está disponível neste dispositivo';

  @override
  String get stickerMotionPickTitle => 'Escolha um efeito de movimento';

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
  String get stickerMotionWobble => 'Balanço';

  @override
  String get stickerMotionTada => 'Ta-da';

  @override
  String get stickerReadyTitle => 'O seu sticker';

  @override
  String get stickerPickEmojiHint => 'Escolha os emojis que combinam com o sticker';

  @override
  String get stickerSend => 'Enviar sticker';

  @override
  String get stickerAnimating => 'A animar…';

  @override
  String get stickerChangeMotion => 'Mudar movimento';

  @override
  String get stickerAnimatePremium => 'Animar · Premium';

  @override
  String get stickerMakeFavorite => 'Adicionar aos favoritos';

  @override
  String get stickerAddToPack => 'Adicionar ao pacote';

  @override
  String get stickerBack => 'Voltar';

  @override
  String get stickerNewPack => 'Novo pacote';

  @override
  String get stickerNewPackHint => 'Dê um nome ao pacote.';

  @override
  String get stickerCreate => 'Criar';

  @override
  String get stickerEditorObjectNotFound => 'Nenhum objeto reconhecido';

  @override
  String get stickerEditorPickObject => 'Selecione um objeto';

  @override
  String get stickerEditorText => 'Texto';

  @override
  String get stickerEditorSelectObject => 'Selecione o objeto';

  @override
  String get stickerWord => 'Sticker';

  @override
  String get stickerEditorUndo => 'Anular';

  @override
  String get stickerEditorRedo => 'Refazer';

  @override
  String get stickerEditorDelete => 'Eliminar';

  @override
  String get stickerEditorDone => 'Concluído';

  @override
  String get stickerEditorBgNone => 'Sem fundo';

  @override
  String get stickerEditorBgSolid => 'Preenchimento';

  @override
  String get stickerEditorBgPill => 'Etiqueta';

  @override
  String get stickerEditorOutline => 'Contorno';

  @override
  String get stickerEditorBackground => 'Fundo';

  @override
  String get stickerEditorRecut => 'Recortar de novo';

  @override
  String get stickerEditorCut => 'Recortar objeto';

  @override
  String get stickerEditorDraw => 'Desenho';

  @override
  String get stickerEditorAdjust => 'Ajustes';

  @override
  String get stickerEditorEmoji => 'Emoji';

  @override
  String get stickerEditorExposure => 'Exposição';

  @override
  String get stickerEditorContrast => 'Contraste';

  @override
  String get stickerEditorSaturation => 'Saturação';

  @override
  String get stickerEditorTapObjects => 'Toque nos objetos a manter';

  @override
  String get stickerEditorObjectSelected => 'Objeto selecionado';

  @override
  String stickerPackInstallFailed(String error) {
    return 'Não foi possível instalar o pacote de stickers: $error';
  }

  @override
  String stickerPackRemoveFailed(String error) {
    return 'Não foi possível remover o pacote de stickers: $error';
  }

  @override
  String get stickerPackRemoveTitle => 'Remover pacote de stickers?';

  @override
  String stickerPackRemoveBody(String title) {
    return 'O pacote \"$title\" fica no catálogo, mas os ficheiros locais serão removidos.';
  }

  @override
  String get stickerPackRemoveAction => 'Remover';

  @override
  String stickerPackRemovedSnack(String title) {
    return '\"$title\" removido deste dispositivo.';
  }

  @override
  String get stickerPackEdit => 'editar';

  @override
  String get stickerPackCoverUpdated => 'Capa do pacote atualizada';

  @override
  String stickerPackFull(int max) {
    return 'Este pacote já tem $max stickers — crie um novo';
  }

  @override
  String get settingsGroupProfile => 'Perfil';

  @override
  String get settingsGroupRecovery => 'Recuperação';

  @override
  String get settingsCaptionAccountRestore => 'O ID e a cópia de segurança servem para recuperar a conta num telemóvel novo. Anote o ID e guarde-o longe do telemóvel.';

  @override
  String get settingsGroupLeave => 'Terminar sessão e eliminar';

  @override
  String get settingsCaptionLeave => 'Terminar sessão apaga os dados só neste dispositivo. Eliminar apaga também o perfil no servidor e não pode ser desfeito.';

  @override
  String get settingsGroupGeneral => 'Geral';

  @override
  String get settingsGroupMessages => 'Mensagens';

  @override
  String get settingsCaptionMessages => 'Qualquer pessoa com o seu telemóvel na mão pode ver o texto e o nome na notificação.';

  @override
  String get settingsGroupCalls => 'Chamadas';

  @override
  String get settingsGroupInApp => 'Dentro da app';

  @override
  String get settingsCaptionInApp => 'Sons e vibração enquanto o Secretly está aberto.';

  @override
  String get settingsGroupNotificationLook => 'Aspeto das notificações';

  @override
  String get settingsGroupBackground => 'Em segundo plano';

  @override
  String get settingsGroupQr => 'Código QR';

  @override
  String get settingsGroupPersonal => 'Pessoal';

  @override
  String get settingsGroupWhoCan => 'Quem pode ver e contactar';

  @override
  String get settingsGroupNewChats => 'Novas conversas';

  @override
  String get settingsGroupSearchBlocking => 'Pesquisa e bloqueios';

  @override
  String get settingsGroupPhoneContacts => 'Contactos do telemóvel';

  @override
  String get settingsGroupInactive => 'Se ficar muito tempo ausente';

  @override
  String get settingsCaptionInactive => 'Se não abrir o Secretly durante esse tempo, a conta é eliminada automaticamente.';

  @override
  String get settingsGroupAppLanguage => 'Idioma da app';

  @override
  String get settingsGroupTranslation => 'Tradução';

  @override
  String get settingsGroupStatus => 'Estado';

  @override
  String get settingsGroupBlocked => 'Se o Secretly estiver bloqueado';

  @override
  String get settingsCaptionBlocked => 'Normalmente não é preciso configurar nada. O proxy e o Orbot são para quando os caminhos alternativos não ajudam.';

  @override
  String get settingsGroupOwnProxy => 'Proxy próprio';

  @override
  String get settingsGroupOffline => 'Sem internet';

  @override
  String get settingsCaptionOffline => 'É um ficheiro, não uma ligação em direto: o contacto lê as mensagens quando abrir o ficheiro.';

  @override
  String get settingsGroupHelpDelivery => 'Ajudar a melhorar a entrega';

  @override
  String get netHowItWorksTitle => 'Como funciona';

  @override
  String get netHowItWorksSubtitle => 'Em palavras simples: contornar bloqueios e enviar sem internet';

  @override
  String get netHowStep1Title => 'Como uma mensagem chega';

  @override
  String get netHowStep1Body => 'O telemóvel cifra a mensagem antes de a enviar. O servidor guarda-a cifrada enquanto o contacto está offline e entrega-a quando ele voltar. O servidor não a consegue ler.';

  @override
  String get netHowStep2Title => 'Se o Secretly estiver bloqueado';

  @override
  String get netHowStep2Body => '«Procurar caminhos alternativos» vem ligado. A app experimenta sozinha um endereço de reserva, uma cópia do servidor («espelho») e grandes redes de entrega («CDN»), difíceis de bloquear por completo. A primeira ligação pode demorar mais.';

  @override
  String get netHowStep3Title => 'Se isso não ajudou';

  @override
  String get netHowStep3Body => 'Peça a alguém de confiança um link de proxy e cole-o em «Proxy de voluntário». Também pode instalar o Orbot, a app da rede Tor. É mais lento e o Orbot gasta bateria.';

  @override
  String get netHowStep4Title => 'Sem internet nenhuma';

  @override
  String get netHowStep4Body => 'Toque em «Enviar sem rede», escolha o contacto e passe-lhe o ficheiro como quiser: pen USB, AirDrop, Bluetooth. Ele abre-o no Secretly. O ficheiro só leva mensagens já escritas na última semana. Ainda não há ligação em direto por Bluetooth nem através de telemóveis próximos.';

  @override
  String get netHowStep5Title => 'Chamadas';

  @override
  String get netHowStep5Body => 'Em «Privacidade» pode ocultar o seu endereço nas chamadas: a chamada passa pelo nosso servidor e o contacto não vê o seu endereço IP. O atraso pode aumentar um pouco.';

  @override
  String get netHowStep6Title => 'Para as mensagens não chegarem tarde';

  @override
  String get netHowStep6Body => 'O sistema do telemóvel pode «adormecer» o Secretly e então as mensagens só chegam quando abrir a app. Em «Fiabilidade» vê o que atrapalha a entrega.';

  @override
  String get settingsHelpGotIt => 'Entendido';

  @override
  String get settingsHelpTip => 'Dica';

  @override
  String get settingsHelpButton => 'Explicação';

  @override
  String get settingsHubAccountGroup => 'Conta e proteção';

  @override
  String get settingsHubTalkGroup => 'Comunicação';

  @override
  String get settingsHubConnectionGroup => 'Ligação';

  @override
  String get settingsHubPhoneGroup => 'Telemóvel';

  @override
  String get settingsHubMoreGroup => 'Mais';

  @override
  String get settingsHubAccountSub => 'Nome, Secretly ID, QR, cópia de segurança';

  @override
  String get settingsHubPrivacySub => 'Quem o vê e lhe pode escrever';

  @override
  String get settingsHubSecuritySub => 'Bloqueio da app, conversas pessoais';

  @override
  String get settingsHubDevicesSub => 'Onde a sua conta está aberta';

  @override
  String get settingsHubNotificationsSub => 'Mensagens, salas, chamadas';

  @override
  String get settingsHubChatsSub => 'Tema, fundos, balões, ícone';

  @override
  String get settingsHubLanguageSub => 'Idioma da app e tradução';

  @override
  String get settingsHubNetworkSub => 'Como o Secretly chega aos servidores';

  @override
  String get settingsHubOfflineSub => 'Passar mensagens num ficheiro';

  @override
  String get settingsHubReliabilitySub => 'O que pode atrasar a entrega';

  @override
  String get settingsHubSystemSub => 'Repor e mensagens do sistema';

  @override
  String get settingsHubInviteSub => 'Partilhar uma ligação';

  @override
  String get settingsHubDonateSub => 'Ajudar o projeto';

  @override
  String get settingsHubSupportSub => 'Escreva-nos';

  @override
  String get settingsHubPolicySub => 'O que é guardado e onde';

  @override
  String get settingsHubAboutSub => 'Versão e licenças';

  @override
  String get settingsIntroAccount => 'Como os outros o veem e como não perder o acesso às conversas.';

  @override
  String get settingsIntroPrivacy => 'Decida quem vê os seus dados e quem o pode contactar.';

  @override
  String get settingsIntroSecurity => 'Proteção caso o telemóvel vá parar a outras mãos.';

  @override
  String get settingsIntroNotifications => 'O que lhe dizer e como. Comece pelo interruptor principal.';

  @override
  String get settingsIntroLanguage => 'O idioma em que o Secretly fala consigo.';

  @override
  String get settingsIntroNetwork => 'Como o Secretly se liga aos servidores. Normalmente não é preciso mudar nada.';

  @override
  String get settingsIntroOffline => 'Sem internet nenhuma, pode passar as mensagens num ficheiro — numa pen USB, por Bluetooth ou noutra app de mensagens.';

  @override
  String get settingsIntroReliability => 'Verificamos se o sistema impede que mensagens e chamadas cheguem a tempo.';

  @override
  String get settingsIntroPower => 'Desligue os efeitos se o telemóvel aquecer ou descarregar depressa.';

  @override
  String get settingsIntroStorage => 'Quanto espaço o Secretly ocupa no telemóvel.';

  @override
  String get settingsIntroSystem => 'Ações de serviço. Use-as só se algo correu mal.';

  @override
  String get settingsGroupShare => 'Partilhar';

  @override
  String get settingsGroupMedia => 'Multimédia';

  @override
  String get settingsGroupData => 'Dados';

  @override
  String get settingsGroupLock => 'Bloqueio';

  @override
  String get settingsGroupManual => 'Configuração manual';

  @override
  String get settingsHelpManual => 'Só é precisa se os caminhos alternativos não ajudaram. Escolha uma opção: um proxy de um voluntário que conheça, SOCKS5 ou Tor através do Orbot.';

  @override
  String get settingsGroupConnection => 'Ligação';

  @override
  String get settingsGroupSend => 'Enviar';

  @override
  String get settingsGroupReceive => 'Receber';

  @override
  String get settingsOpenPersonalChats => 'Abrir conversas pessoais';

  @override
  String get settingsOpenPersonalChatsSub => 'A sua coleção oculta de conversas';

  @override
  String get offlineStep1Title => 'Crie um ficheiro';

  @override
  String get offlineStep1Body => 'Escolha um contacto — o ficheiro leva as suas mensagens cifradas para essa pessoa da última semana.';

  @override
  String get offlineStep2Title => 'Passe-o como quiser';

  @override
  String get offlineStep2Body => 'Pen USB, Bluetooth, AirDrop, outra app de mensagens. Só o destinatário consegue ler as mensagens.';

  @override
  String get offlineStep3Title => 'O contacto abre o ficheiro';

  @override
  String get offlineStep3Body => 'No Secretly: «Sem internet» → «Abrir um ficheiro de mensagens». As mensagens aparecem na conversa.';

  @override
  String get translateSameLanguage => 'A mensagem já está neste idioma';

  @override
  String get translateUndetected => 'Não foi possível detetar o idioma. Escolha o idioma de origem em Definições → Idioma.';

  @override
  String get translateUnsupported => 'O tradutor do telemóvel ainda não conhece este idioma';

  @override
  String get translateDownloadFailed => 'Não foi possível transferir o pacote de idioma. Verifique a ligação e toque de novo.';

  @override
  String get translateFailed => 'Não foi possível traduzir. Toque de novo.';

  @override
  String get translateNothing => 'Não há nada para traduzir aqui';

  @override
  String get translateDownloading => 'A transferir o pacote de idioma — só é preciso uma vez';

  @override
  String get translateButtonTooltip => 'Traduzir';

  @override
  String get attachmentMetadataScrubFailed => 'Não foi possível remover a localização e os dados do telemóvel deste ficheiro, por isso não foi enviado. Experimente outra foto ou envie-a como ficheiro.';

  @override
  String get backupServerWrongPassword => 'Palavra-passe errada ou não há cópia para este ID de perfil. Verifique o ID, o teclado e as maiúsculas.';

  @override
  String backupServerLocked(String time) {
    return 'Demasiadas palavras-passe erradas a partir desta rede. Tente depois das $time ou a partir de outra rede.';
  }

  @override
  String get backupServerSection => 'Cópia no servidor';

  @override
  String get backupServerDelete => 'Eliminar cópia do servidor';

  @override
  String get backupServerDeleteFooter => 'A cópia cifrada é removida do servidor. As cópias neste dispositivo e em ficheiros ficam.';

  @override
  String get backupServerDeleteConfirmTitle => 'Eliminar a cópia do servidor?';

  @override
  String get backupServerDeleteConfirmBody => 'Não poderá restaurar as conversas a partir do servidor num telemóvel novo. A cópia automática para o servidor será desligada. Não é possível anular.';

  @override
  String get backupServerDeleteConfirm => 'Eliminar';

  @override
  String get backupServerDeleteDone => 'Cópia eliminada do servidor';

  @override
  String get backupServerDeleteNone => 'Não havia cópia no servidor';

  @override
  String get backupServerDeleteFailed => 'Não foi possível eliminar a cópia. Verifique a ligação e tente de novo.';

  @override
  String get backupAutoErrorNoPassword => 'A cópia automática não está a ser criada: a palavra-passe da cópia não está definida. Defina-a — sem ela a cópia não pode ser cifrada.';

  @override
  String get backupAutoErrorWeakPassword => 'A cópia automática não está a ser criada: a palavra-passe já não cumpre os requisitos. Defina uma nova.';

  @override
  String backupKeystoreUnreadable(String slot) {
    return 'Não foi possível ler a chave «$slot» do armazenamento protegido do telemóvel, por isso a cópia não foi criada. As conversas neste telemóvel estão intactas. Contacte o suporte — isto resolve-se sem perder dados.';
  }

  @override
  String get stickerDeleteTitle => 'Eliminar o sticker?';

  @override
  String stickerDeleteBody(String title) {
    return 'O sticker será removido de «$title». Os que já enviou nas conversas ficam lá.';
  }

  @override
  String get stickerDeleteLastTitle => 'Eliminar o pacote inteiro?';

  @override
  String stickerDeleteLastBody(String title) {
    return 'É o último sticker de «$title». Ao eliminá-lo, elimina o pacote inteiro.';
  }

  @override
  String get stickerDeleteAction => 'Eliminar';

  @override
  String get stickerPackSettings => 'Definições do pacote';

  @override
  String get stickerMore => 'Mais';

  @override
  String get stickerPackRemoveFromMine => 'Remover dos meus pacotes';

  @override
  String stickerPackRemoveFromMineBody(String title) {
    return '«$title» vai desaparecer do seu painel. O autor e os outros mantêm-no; pode voltar a adicioná-lo tocando num sticker dele numa conversa.';
  }

  @override
  String get stickerPackDeleteWhole => 'Eliminar pacote';

  @override
  String get stickerPackDeleteWholeTitle => 'Eliminar o pacote?';

  @override
  String stickerPackDeleteWholeBody(String title) {
    return 'O pacote «$title» será eliminado deste dispositivo. Os stickers já enviados ficam nas conversas.';
  }

  @override
  String get stickerMakeCover => 'Usar como capa';

  @override
  String get stickerRemoveFromFavorites => 'Remover dos favoritos';

  @override
  String get stickerRemovedFromFavorites => 'Removido dos favoritos';

  @override
  String stickerAddToThisPack(String title) {
    return 'Adicionar a «$title»';
  }

  @override
  String get stickerAddSticker => 'Adicionar sticker';

  @override
  String get welcomeTagline => 'Sem número nem e-mail. A sua conta é uma chave que vive apenas nos seus dispositivos.';

  @override
  String get welcomeCreateAccount => 'Criar conta';

  @override
  String get welcomeHaveAccount => 'Já tenho uma conta';

  @override
  String welcomeTermsNotice(String terms, String privacy) {
    return 'Ao continuar, aceita os $terms e a $privacy';
  }

  @override
  String get welcomeTermsLink => 'termos';

  @override
  String get welcomePrivacyLink => 'política de privacidade';

  @override
  String get welcomeNameTitle => 'Como se chama?';

  @override
  String get welcomeNameBody => 'Os seus contactos verão este nome. Pode alterá-lo.';

  @override
  String get welcomeNameHint => 'Nome ou alcunha';

  @override
  String get welcomeKeysStepIdentity => 'A criar a chave de identidade';

  @override
  String get welcomeKeysStepPrekeys => 'A preparar chaves para as primeiras mensagens';

  @override
  String get welcomeKeysStepStorage => 'A cifrar o armazenamento';

  @override
  String get welcomeKeysReady => 'As chaves estão prontas';

  @override
  String get welcomeKeysNote => 'As chaves são criadas neste dispositivo — o servidor nunca as vê';

  @override
  String get welcomeBackupTitle => 'Cópia de segurança';

  @override
  String get welcomeBackupBodyCloud => 'As conversas sobrevivem à perda do telemóvel. A cópia é cifrada com uma palavra-passe que só você conhece.';

  @override
  String get welcomeBackupBodyDevice => 'A cópia fica neste dispositivo. Passe-a para um novo juntamente com a palavra-passe.';

  @override
  String get welcomeBackupInCloud => 'Na nuvem';

  @override
  String get welcomeBackupOnDevice => 'No dispositivo';

  @override
  String get welcomeBackupPasswordHint => 'Crie uma palavra-passe';

  @override
  String get welcomeBackupPasswordRepeatHint => 'Repita a palavra-passe';

  @override
  String get welcomePasswordShow => 'Mostrar';

  @override
  String get welcomePasswordHide => 'Ocultar';

  @override
  String get welcomePasswordStrong => 'Forte';

  @override
  String get welcomePasswordVeryStrong => 'Muito forte';

  @override
  String get welcomeBackupEnable => 'Ativar cópia';

  @override
  String get welcomeBackupLater => 'Configurar mais tarde';

  @override
  String get welcomeBackupOnTitle => 'Cópia ativada';

  @override
  String welcomeBackupOnBody(String schedule) {
    return '$schedule. Pode alterar isto nas Definições.';
  }

  @override
  String get welcomeNotifyTitle => 'Não perca mensagens';

  @override
  String get welcomeNotifyBody => 'A Apple e a Google só transmitem um sinal de que chegou algo novo — o texto nunca passa por elas.';

  @override
  String get welcomeNotifyPreviewMessage => 'Nova mensagem';

  @override
  String get welcomeNotifyPreviewCall => 'Chamada recebida';

  @override
  String get welcomeNotifyNow => 'agora';

  @override
  String get welcomeNotifyAllow => 'Permitir notificações';

  @override
  String get welcomeNotifyNotNow => 'Agora não';

  @override
  String welcomeDoneTitle(String name) {
    return 'Bem-vindo(a), $name';
  }

  @override
  String get welcomeDoneTitleNoName => 'Bem-vindo(a)';

  @override
  String get welcomeDoneBody => 'A conta está pronta. Convide as pessoas com quem quer conversar.';

  @override
  String get welcomeDoneIdCaption => 'O seu Secretly ID — é por ele que o encontram e que se restaura a conta. Guarde-o.';

  @override
  String get welcomeCopy => 'Copiar';

  @override
  String get welcomeCopied => 'Copiado';

  @override
  String get welcomeOpenApp => 'Abrir o Secretly';

  @override
  String get welcomeRestoreTitle => 'Restauro';

  @override
  String get welcomeRestoreSubtitle => 'De onde recuperar a conta?';

  @override
  String get welcomeRestoreCloudTitle => 'Cópia na nuvem';

  @override
  String get welcomeRestoreCloudBody => 'Precisa do Secretly ID e da palavra-passe da cópia';

  @override
  String get welcomeRestoreCloudFormBody => 'Introduza o Secretly ID e a palavra-passe da cópia.';

  @override
  String get welcomeRestoreBackupPasswordHint => 'Palavra-passe da cópia';

  @override
  String get welcomeRestoreFileTitle => 'Ficheiro no dispositivo';

  @override
  String get welcomeRestoreFileFormTitle => 'Ficheiro da cópia';

  @override
  String get welcomeRestoreFileFormBody => 'Escolha a cópia e introduza a palavra-passe.';

  @override
  String get welcomeRestoreFilePick => 'Procurar cópia no dispositivo';

  @override
  String get welcomeRestoreFileChosen => 'Ficheiro escolhido';

  @override
  String get welcomeRestoreFileOther => 'Alterar';

  @override
  String get welcomeRestoreStepDownload => 'A transferir a cópia';

  @override
  String get welcomeRestoreStepDecrypt => 'A verificar a palavra-passe e a decifrar';

  @override
  String get welcomeRestoreStepApply => 'A recuperar conversas e contactos';

  @override
  String get welcomeRestoreNote => 'A cópia é decifrada neste dispositivo. O servidor não vê o conteúdo.';

  @override
  String get welcomeNewLoginTitle => 'É você a iniciar sessão?';

  @override
  String get welcomeNewLoginBody => 'Um novo dispositivo pede acesso à sua conta. Permita só se o dispositivo for seu.';

  @override
  String get welcomeNewLoginUnknownDevice => 'Novo dispositivo';

  @override
  String welcomeNewLoginTime(String time) {
    return 'Hoje às $time';
  }

  @override
  String get welcomeNewLoginSyncSection => 'O que passar para o novo dispositivo';

  @override
  String get welcomeNewLoginApprove => 'Sim, sou eu';

  @override
  String get welcomeNewLoginDecline => 'Não — recusar o acesso';

  @override
  String get welcomeStart => 'Começar';

  @override
  String get welcomeDesktopChooseTitle => 'Ligue este computador';

  @override
  String get welcomeDesktopChooseBody => 'O mais rápido é através de um telemóvel que já tenha o Secretly. As conversas passam todas para aqui.';

  @override
  String get welcomeOr => 'ou';

  @override
  String get welcomeDesktopNewAccount => 'Nova conta';

  @override
  String get welcomeMoreInfo => 'Saber mais';

  @override
  String get welcomeDesktopQrTitle => 'Leia com o telemóvel';

  @override
  String welcomeDesktopUsePhonePrompt(String link) {
    return 'Tem à mão um telemóvel com o Secretly? $link — assim o telemóvel não perde o acesso.';
  }

  @override
  String get welcomeDesktopUsePhoneLink => 'Entre através dele';

  @override
  String get welcomeDesktopTakeOverUsePhone => 'Ligar através do telemóvel';

  @override
  String get welcomeDesktopKitKeepApart => 'Guarde-o fora deste computador — numa pen USB ou na nuvem.';

  @override
  String get pickerDone => 'OK';

  @override
  String get chatSwipeMute => 'Silenciar';

  @override
  String get chatSwipeUnmute => 'Com som';

  @override
  String get iconStyleClassic => 'Clássico';

  @override
  String get iconStyleGlossy => 'Brilhante';

  @override
  String get iconStyleClay => 'Argila';

  @override
  String get iconStyleFrost => 'Fosco';

  @override
  String get iconStylePastel => 'Pastel';

  @override
  String get iconStyleNeon => 'Neon';

  @override
  String get iconStyleAurora => 'Aurora';

  @override
  String get iconStyleCircles => 'Círculos';

  @override
  String get iconStyleStickers => 'Autocolantes';

  @override
  String get iconStyleMono => 'Monólito';

  @override
  String get iconStyleGlass => 'Liquid Glass';

  @override
  String get settingsRowReliability => 'Fiabilidade';

  @override
  String get settingsRowNeedsAttention => 'Requer atenção';

  @override
  String get settingsRowPower => 'Energia';

  @override
  String get settingsRowPowerSub => 'Menos aquecimento e consumo de bateria';

  @override
  String get settingsRowSystemNotice => 'Há uma mensagem do sistema';

  @override
  String get settingsRowInvite => 'Convidar amigos';

  @override
  String get settingsRowDonate => 'Apoiar a Secretly';

  @override
  String get settingsRowSupport => 'Suporte';

  @override
  String get settingsRowPolicy => 'Política de privacidade';

  @override
  String get settingsRowAbout => 'Sobre a Secretly';

  @override
  String get settingsProfileCardSub => 'Secretly ID, perfil QR';

  @override
  String get settingsProfileQr => 'Código QR do perfil';

  @override
  String settingsSearchNoResults(String query) {
    return 'Nenhum resultado para «$query»';
  }

  @override
  String get settingsPremiumTeaser => 'Mais limites, temas, molduras e muito mais';

  @override
  String get appearanceTitle => 'Aparência';

  @override
  String get appearanceResetTitle => 'Repor a aparência?';

  @override
  String get appearanceResetBody => 'O modo, o tema, o fundo, o fundo das conversas, os balões, o tamanho do texto, as cores e o estilo dos ícones voltam ao padrão. As definições de proteção e o ícone da app não mudam.';

  @override
  String get appearanceTabTheme => 'Tema';

  @override
  String get appearanceTabThemeDesc => 'Modo e cores da interface';

  @override
  String get appearanceTabWallpaper => 'Fundo';

  @override
  String get appearanceTabWallpaperDesc => 'Fundo dentro das conversas';

  @override
  String get appearanceTabBubbles => 'Balões';

  @override
  String get appearanceTabIcons => 'Ícones';

  @override
  String get appearanceTabIconsDesc => 'Estilo dos ícones das definições';

  @override
  String get appearanceTabAppIcon => 'Ícone';

  @override
  String get appearanceTabAppIconDesc => 'Ícone no ecrã principal';

  @override
  String get appearanceTabBehavior => 'Comportamento';

  @override
  String get appearanceTabBehaviorDesc => 'Proteção e visibilidade';

  @override
  String get appearanceModeLight => 'Claro';

  @override
  String get appearanceModeDark => 'Escuro';

  @override
  String get appearanceModeAuto => 'Auto';

  @override
  String get appearanceAllWallpapers => 'Mais';

  @override
  String get appearanceNickColors => 'Cor dos nomes nas respostas';

  @override
  String get appearanceIndicatorColors => 'Cor dos vistos e indicadores';

  @override
  String appearanceTabPosition(int current, int total) {
    return 'Categoria $current de $total';
  }

  @override
  String get appearancePrevTab => 'Categoria anterior';

  @override
  String get appearanceNextTab => 'Categoria seguinte';

  @override
  String get appearanceModified => 'alterado';

  @override
  String get appearanceHideScreen => 'Ocultar o conteúdo do ecrã';

  @override
  String get appearanceHideScreenAndroid => 'As capturas e a gravação do ecrã ficam bloqueadas e a pré-visualização da app fica vazia. A partilha de ecrã e algumas ferramentas de acessibilidade deixam de funcionar.';

  @override
  String get appearanceHideScreenIos => 'O conteúdo fica oculto no seletor de apps. O iOS não permite às apps bloquear capturas de ecrã.';

  @override
  String get appearanceHideScreenRefused => 'O sistema recusou a definição: o conteúdo do ecrã não está oculto.';

  @override
  String get appearanceAppIconAndroidNote => 'O ícone muda quando o ecrã principal for atualizado; pode demorar alguns segundos.';

  @override
  String get desktopAppearanceIconStyle => 'Estilo dos ícones';

  @override
  String get desktopAppearanceIconStyleHint => 'Ícones das secções de definições. Cada dispositivo guarda a sua escolha.';

  @override
  String get appearanceTabText => 'Texto';

  @override
  String get appearanceTabTextDesc => 'Tamanho, nomes, vistos';

  @override
  String get appearanceTabBackground => 'Fundo';

  @override
  String get appearanceTabBackgroundDesc => 'Fundos suaves e desfocados para os temas escuro e claro';

  @override
  String get appearanceTabBubblesShapeDesc => 'Cor e forma das mensagens';

  @override
  String get appearanceTextSize => 'Tamanho do texto';

  @override
  String get appearanceBubbleRadius => 'Arredondamento dos cantos';

  @override
  String get appBackdropTheme => 'Do tema';

  @override
  String get appBackdropDusk => 'Crepúsculo';

  @override
  String get appBackdropOcean => 'Oceano';

  @override
  String get appBackdropSunset => 'Pôr do sol';

  @override
  String get appBackdropMint => 'Menta';

  @override
  String get appBackdropLavender => 'Lavanda';

  @override
  String get appBackdropPeach => 'Pêssego';

  @override
  String get appBackdropAurora => 'Aurora';

  @override
  String get appBackdropBerry => 'Bagas';

  @override
  String get appBackdropAmber => 'Âmbar';

  @override
  String get appBackdropSilver => 'Prateado';

  @override
  String mvCounter(int current, int total) {
    return '$current de $total';
  }

  @override
  String get mvReply => 'Responder';

  @override
  String get mvForward => 'Reencaminhar';

  @override
  String get mvEdit => 'Editar';

  @override
  String get mvShare => 'Partilhar';

  @override
  String get mvDelete => 'Eliminar';

  @override
  String get mvMenu => 'Mais';

  @override
  String get mvSaveToGallery => 'Guardar na galeria';

  @override
  String get mvSaveAsFile => 'Guardar como ficheiro';

  @override
  String get mvShowInChat => 'Mostrar na conversa';

  @override
  String get mvAllMedia => 'Todo o conteúdo';

  @override
  String mvAllMediaCount(int count) {
    return 'Todo o conteúdo · $count';
  }

  @override
  String get mvCopy => 'Copiar';

  @override
  String get mvCopied => 'Copiado';

  @override
  String get mvShowFullCaption => 'Mostrar tudo';

  @override
  String get mvDeletePhotoTitle => 'Eliminar a foto?';

  @override
  String get mvDeleteVideoTitle => 'Eliminar o vídeo?';

  @override
  String get mvDeleteOwnHint => 'Pode eliminar só para si ou para ambos.';

  @override
  String get mvDeleteOwnGroupHint => 'Pode eliminar só para si ou para todos.';

  @override
  String get mvDeleteTheirsHint => 'As fotos e vídeos de outras pessoas são eliminados só para si.';

  @override
  String get mvDeleteLocalHint => 'Será eliminado só neste dispositivo.';

  @override
  String mvDeleteForBoth(String name) {
    return 'Eliminar para mim e para $name';
  }

  @override
  String get mvDeleteForEveryone => 'Eliminar para todos';

  @override
  String get mvDeleteForMeOnly => 'Eliminar só para mim';

  @override
  String get mvDeleteForMe => 'Eliminar para mim';

  @override
  String get mvPhotoDeleted => 'Foto eliminada';

  @override
  String get mvVideoDeleted => 'Vídeo eliminado';

  @override
  String get mvSavedToGallery => 'Guardado na galeria';

  @override
  String get mvChangesSaved => 'Alterações guardadas';

  @override
  String get mvYou => 'Você';

  @override
  String get mvPlay => 'Reproduzir';

  @override
  String get mvPause => 'Pausa';

  @override
  String get mvReplay => 'Ver novamente';

  @override
  String get mvMute => 'Desativar som';

  @override
  String get mvUnmute => 'Ativar som';

  @override
  String get mvSpeed => 'Velocidade';

  @override
  String get mvSeekBack => '−5 s';

  @override
  String get mvSeekForward => '+5 s';

  @override
  String get meDone => 'Concluído';

  @override
  String get meTabCrop => 'Recortar';

  @override
  String get meTabDraw => 'Desenho';

  @override
  String get meTabAdjust => 'Ajustes';

  @override
  String get meAspectFree => 'Livre';

  @override
  String get meAspectOriginal => 'Original';

  @override
  String get meReset => 'Repor';

  @override
  String get meRotate => 'Rodar';

  @override
  String get meFlip => 'Inverter';

  @override
  String get meStraighten => 'Endireitar';

  @override
  String get meToolPen => 'Caneta';

  @override
  String get meToolMarker => 'Marcador';

  @override
  String get meToolNeon => 'Néon';

  @override
  String get meToolEraser => 'Borracha';

  @override
  String get meToolText => 'Texto';

  @override
  String get meBrushSize => 'Espessura';

  @override
  String get meHintDraw => 'Desenhe com o dedo sobre a foto';

  @override
  String get meHintText => 'Toque na foto para adicionar texto';

  @override
  String get meHintEraser => 'Deslize sobre uma linha para a apagar';

  @override
  String get meTextPlaceholder => 'Escreva o texto';

  @override
  String get meTextBackground => 'Fundo';

  @override
  String get meTextHelp => 'Pode arrastar o texto pela foto. Toque nele para editar.';

  @override
  String get meBrightness => 'Brilho';

  @override
  String get meContrast => 'Contraste';

  @override
  String get meSaturation => 'Saturação';

  @override
  String get meWarmth => 'Temperatura';

  @override
  String get meVignette => 'Vinheta';

  @override
  String get meCompare => 'Comparar';

  @override
  String get meUndo => 'Anular';

  @override
  String get meRedo => 'Refazer';

  @override
  String get meDiscardTitle => 'Descartar as alterações?';

  @override
  String get meDiscardBody => 'As alterações desta foto não serão guardadas.';

  @override
  String get meDiscardAction => 'Descartar alterações';

  @override
  String mvDateToday(String time) {
    return 'hoje, $time';
  }

  @override
  String mvDateYesterday(String time) {
    return 'ontem, $time';
  }

  @override
  String get vnZoom => 'Zoom';

  @override
  String vnNoteTitle(String name) {
    return '$name · nota de vídeo';
  }

  @override
  String get vnScrubHint => 'Deslize para o lado para recuar';

  @override
  String get composerEmoji => 'Emojis, autocolantes e GIF';

  @override
  String get emojiPanelKeyboard => 'Teclado';

  @override
  String get emojiPanelExpand => 'Expandir o painel';

  @override
  String get emojiPanelSearchHint => 'Pesquisar emojis: riso, gato, café';

  @override
  String get emojiPanelResults => 'Resultados';

  @override
  String get emojiPanelNothingFound => 'Nada encontrado. Experimente «riso», «gato» ou «café».';

  @override
  String get emojiPanelFavoritesEmpty => 'Mantenha um autocolante premido para o adicionar aos favoritos';

  @override
  String get emojiPanelPreviewHint => 'Deslize pelos autocolantes e solte para ver o menu';

  @override
  String get emojiPanelGifTrending => 'Em destaque';

  @override
  String get emojiPanelGifNotFound => 'Nenhum GIF encontrado';

  @override
  String get emojiPanelGifLaugh => 'Riso';

  @override
  String get emojiPanelGifLove => 'Amor';

  @override
  String get emojiPanelGifApproval => 'Aprovação';

  @override
  String get emojiPanelGifHello => 'Olá';

  @override
  String get emojiPanelGifHug => 'Abraço';

  @override
  String get emojiPanelGifCrying => 'Choro';

  @override
  String get emojiPanelGifExcited => 'Entusiasmo';

  @override
  String get emojiPanelGifThinking => 'A pensar';

  @override
  String get emojiPanelGifSleepy => 'Sono';

  @override
  String get emojiPanelGifAngry => 'Raiva';

  @override
  String get emojiPanelGifShocked => 'Choque';

  @override
  String get emojiPanelGifDance => 'Dança';

  @override
  String get emojiPanelGifParty => 'Festa';

  @override
  String get emojiPanelGifCats => 'Gatos';

  @override
  String get emojiPanelGifDogs => 'Cães';

  @override
  String get emojiPanelGifFire => 'Fogo';

  @override
  String get emojiPanelGifFood => 'Comida';

  @override
  String get emojiPanelGifSport => 'Desporto';

  @override
  String emojiPanelStickerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count autocolantes',
      one: '$count autocolante',
    );
    return '$_temp0';
  }

  @override
  String get chatListTimeNow => 'agora';

  @override
  String chatListTimeMinutes(int count) {
    return '$count min';
  }

  @override
  String get chatListCallInProgress => 'Chamada em curso';

  @override
  String get chatListCallRinging => 'A chamar…';

  @override
  String get eliteBadgeTeamTitle => 'Equipa Secretly';

  @override
  String get eliteBadgeTeamBody => 'Esta marca confirma que o utilizador faz parte da equipa de desenvolvimento do Secretly.';

  @override
  String get eliteBadgeStatusLabel => 'Estado';

  @override
  String get eliteBadgeRoleFounder => 'Fundador';

  @override
  String get eliteBadgeRoleTester => 'Testador';

  @override
  String get mvEditedTitle => 'Foto editada';

  @override
  String get mvEditedHint => 'O original não muda — será enviada uma cópia editada.';

  @override
  String get mvEditedSend => 'Enviar cópia';

  @override
  String get mvEditedDiscard => 'Descartar alterações';

  @override
  String get mvEditedSent => 'Foto editada enviada';

  @override
  String get chatTranslateMenuItem => 'Tradução';

  @override
  String get chatTranslateSheetTitle => 'Tradução nesta conversa';

  @override
  String get chatTranslateModeLabel => 'Modo';

  @override
  String get chatTranslateModeInherit => 'Como nas Definições';

  @override
  String get chatTranslateModeOff => 'Desativada';

  @override
  String get chatTranslateModeButton => 'Botão «Traduzir»';

  @override
  String get chatTranslateModeAuto => 'Traduzir automaticamente';

  @override
  String get chatTranslateFrom => 'Traduzir de';

  @override
  String get chatTranslateTo => 'Traduzir para';

  @override
  String get chatTranslateAutoDetect => 'Detetar automaticamente';

  @override
  String get chatTranslateAppLanguage => 'Idioma da aplicação';

  @override
  String get chatTranslateReset => 'Repor as Definições';

  @override
  String get chatTranslateSameLanguagePair => 'A língua de origem e a de destino são iguais';

  @override
  String get chatTranslateAllLanguages => 'Todas as línguas';

  @override
  String get chatTranslatePrivacyNote => 'A tradução é feita no telemóvel — o texto não é enviado para lado nenhum. O pacote de idioma é transferido uma vez.';

  @override
  String get pinnedMessageUnavailable => 'Mensagem indisponível neste dispositivo';

  @override
  String get reactionAllEmoji => 'Todos os emojis';

  @override
  String get composerRecordVoice => 'Mensagem de voz';

  @override
  String get composerRecordVideo => 'Mensagem de vídeo';

  @override
  String get composerRecordHint => 'Mantenha premido para gravar; toque para alternar';

  @override
  String get videoNoteHintTooShort => 'Curto demais — mantenha premido mais tempo';

  @override
  String get videoNoteHintLimitReached => 'Limite atingido — 1 minuto';

  @override
  String get videoNoteHintRetake => 'Mantenha o botão premido para gravar de novo';

  @override
  String get videoNoteHintNoPermission => 'O vídeo precisa de câmara e microfone';

  @override
  String get videoNoteHintCameraFailed => 'Câmara indisponível — tente novamente';

  @override
  String get videoNoteRecSlideToCancel => 'Deslize para a esquerda para cancelar';

  @override
  String get videoNoteRecReleaseToDelete => 'Solte para eliminar';

  @override
  String get videoNoteRecPause => 'Pausa';

  @override
  String get videoNoteRecResume => 'Continuar';

  @override
  String get videoNoteRecStop => 'Parar e ver';

  @override
  String get videoNoteRecDelete => 'Eliminar';

  @override
  String get videoNoteRecRetake => 'Gravar de novo';

  @override
  String get videoNoteRecLooped => 'em ciclo';

  @override
  String get videoNoteRecFlip => 'Trocar câmara';

  @override
  String get videoNoteRecLight => 'Luz';

  @override
  String get videoNoteRecPlay => 'Reproduzir';

  @override
  String get videoNoteRecTrimStart => 'Início do clipe';

  @override
  String get videoNoteRecTrimEnd => 'Fim do clipe';

  @override
  String get videoNoteRecCameraUnavailable => 'Câmara indisponível';

  @override
  String get voiceHintHoldToRecord => 'Mantenha premido para gravar áudio';

  @override
  String get voiceHintTooShort => 'Curto demais — mantenha premido mais tempo';

  @override
  String get voiceHintNoPermission => 'Sem acesso ao microfone';

  @override
  String get voiceHintFailed => 'Não foi possível gravar o áudio';

  @override
  String get voiceRecSlideToCancel => 'Deslize para cancelar';

  @override
  String get voiceRecReleaseToDelete => 'Solte para apagar';

  @override
  String get voiceRecDeleted => 'Gravação apagada';

  @override
  String get voiceRecStop => 'Parar e ouvir';

  @override
  String get voiceRecPlay => 'Reproduzir';

  @override
  String get voiceRecPause => 'Pausa';

  @override
  String get emojiCategorySmileys => 'Emoticons';

  @override
  String get emojiCategoryPeople => 'Pessoas';

  @override
  String get emojiCategoryAnimals => 'Animais e natureza';

  @override
  String get emojiCategoryFood => 'Comida e bebida';

  @override
  String get emojiCategoryTravel => 'Viagens e lugares';

  @override
  String get emojiCategoryActivities => 'Atividades';

  @override
  String get emojiCategoryObjects => 'Objetos';

  @override
  String get emojiCategorySymbols => 'Símbolos';

  @override
  String get emojiCategoryFlags => 'Bandeiras';

  @override
  String get voicePlaybackSpeed => 'Velocidade de reprodução';

  @override
  String get mvVideoOpenFailed => 'Não foi possível abrir o vídeo';

  @override
  String get mvRetry => 'Tentar novamente';

  @override
  String get mvVideoBuffering => 'A carregar o vídeo…';

  @override
  String get appIconChangeFailed => 'Não foi possível alterar o ícone da app. Tente novamente.';

  @override
  String get chatUnreadMessagesDivider => 'Mensagens não lidas';

  @override
  String get premiumHubTitle => 'Premium';

  @override
  String get premiumHubRestore => 'Restaurar';

  @override
  String get premiumHubChipFree => 'Plano gratuito';

  @override
  String get premiumHubChipActive => 'Premium ativo';

  @override
  String get premiumHubHeroFree => 'Secretly Premium';

  @override
  String get premiumHubHeroPremium => 'Parabéns!';

  @override
  String get premiumHubSubFree => 'Molduras, fundos animados, transcrição de áudios e limites maiores. Eis o que a subscrição desbloqueia.';

  @override
  String get premiumHubSubPremium => 'Tudo abaixo já está desbloqueado. Obrigado por apoiar o Secretly.';

  @override
  String get premiumHubSeenAs => 'Assim o veem nas conversas';

  @override
  String get premiumHubPlan => 'Plano';

  @override
  String get premiumHubPlanPremium => 'Premium';

  @override
  String get premiumHubPlanLifetime => 'Premium · Vitalício';

  @override
  String get premiumHubPlanTeam => 'Premium · Equipa';

  @override
  String get premiumHubPlanLegacy => 'Premium · Apoio inicial';

  @override
  String get premiumHubRenews => 'Próxima renovação';

  @override
  String get premiumHubPayment => 'Pagamento';

  @override
  String get premiumHubOneTime => 'pagamento único';

  @override
  String get premiumHubManage => 'Gerir subscrição';

  @override
  String get premiumHubFramesCovers => 'MOLDURAS E CAPAS';

  @override
  String get premiumHubAll => 'Todos';

  @override
  String get premiumHubFramesNote => 'Algumas molduras e capas são gratuitas. O Premium desbloqueia as restantes.';

  @override
  String get premiumHubGroupProfile => 'PERFIL';

  @override
  String get premiumHubGroupChats => 'CONVERSAS E ESTILO';

  @override
  String get premiumHubGroupFeatures => 'FUNCIONALIDADES';

  @override
  String get premiumHubStatusName => 'Estado com emoji';

  @override
  String get premiumHubStatusDesc => 'Um emoji junto ao nome nas conversas e no perfil';

  @override
  String get premiumHubBadgeName => 'Distintivo Premium';

  @override
  String get premiumHubBadgeDesc => 'Uma marca Premium junto ao seu nome';

  @override
  String get premiumHubVideoName => 'Avatar em vídeo';

  @override
  String get premiumHubVideoDesc => 'Um vídeo curto em vez de uma foto';

  @override
  String get premiumHubCoverName => 'Capa própria';

  @override
  String get premiumHubCoverDesc => 'Uma foto ou vídeo na capa do perfil';

  @override
  String get premiumHubWallpaperName => 'Fundos animados';

  @override
  String get premiumHubWallpaperDesc => 'Fundos animados e temas premium';

  @override
  String get premiumHubStickersName => 'Stickers premium';

  @override
  String get premiumHubStickersDesc => 'Pacotes de stickers premium';

  @override
  String get premiumHubAppIconName => 'Ícone da app';

  @override
  String get premiumHubAppIconDesc => 'Ícones premium no ecrã principal';

  @override
  String get premiumHubRingtonesName => 'Toques';

  @override
  String get premiumHubRingtonesDesc => 'Os seus sons de chamada e mensagens';

  @override
  String get premiumHubVoiceName => 'IA: voz para texto';

  @override
  String get premiumHubVoiceDesc => 'Transcrição de áudios no próprio dispositivo';

  @override
  String get premiumHubVoiceSample => 'Chego às 7';

  @override
  String get premiumHubDevicesName => 'Vários dispositivos';

  @override
  String get premiumHubDevicesDesc => 'Secretly no computador e noutros dispositivos';

  @override
  String premiumHubFilesName(String size) {
    return 'Ficheiros até $size';
  }

  @override
  String premiumHubFilesDesc(String size) {
    return 'Em vez de $size no plano gratuito';
  }

  @override
  String premiumHubCallsName(int count) {
    return 'Chamadas até $count pessoas';
  }

  @override
  String premiumHubCallsDesc(int count) {
    return 'Em vez de $count no plano gratuito';
  }

  @override
  String get premiumHubGroupsName => 'Mais grupos e salas próprios';

  @override
  String premiumHubGroupsDesc(int premium, int free) {
    return 'Até $premium em vez de $free, sem limite para participar';
  }

  @override
  String get premiumHubLimits => 'LIMITES: FREE E PREMIUM';

  @override
  String get premiumHubColFree => 'Free';

  @override
  String get premiumHubColPremium => 'Premium';

  @override
  String get premiumHubLimitFiles => 'Ficheiros';

  @override
  String get premiumHubLimitCalls => 'Participantes da chamada';

  @override
  String get premiumHubLimitOwnGroups => 'Grupos e salas próprios';

  @override
  String get premiumHubLimitJoinedGroups => 'Grupos em que participa';

  @override
  String get premiumHubLimitDevices => 'Dispositivos';

  @override
  String get premiumHubLimitCosmetics => 'Molduras e capas';

  @override
  String get premiumHubUnlimited => 'sem limite';

  @override
  String get premiumHubSeveral => 'vários';

  @override
  String get premiumHubSome => 'alguns';

  @override
  String get premiumHubAllValue => 'todos';

  @override
  String get premiumHubSoon => 'EM BREVE NO PREMIUM';

  @override
  String get premiumHubSoonChip => 'Em breve';

  @override
  String get premiumHubSoonSpaces => 'Spaces: canais e comunidades';

  @override
  String get premiumHubSoonStickers => 'Os seus próprios pacotes de stickers';

  @override
  String get premiumHubSoonStories => 'Histórias que desaparecem';

  @override
  String get premiumHubSoonWatch => 'Ver vídeos em conjunto nas chamadas';

  @override
  String get premiumHubSoonHd => 'Videochamadas HD e supressão de ruído';

  @override
  String get premiumHubGet => 'Obter Premium';

  @override
  String premiumHubSizeMb(int n) {
    return '$n MB';
  }

  @override
  String premiumHubSizeGb(int n) {
    return '$n GB';
  }

  @override
  String get premiumHubLogoHint => 'Logótipo do Secretly feito de pirilampos. Arraste para inclinar.';

  @override
  String get translucentCardsTitle => 'Cartões translúcidos';

  @override
  String get translucentCardsSubtitle => 'Os cartões das definições, perfis e janelas deixam ver o fundo. Desative para cartões opacos.';

  @override
  String get teamCoversTitle => 'Equipa Secretly';

  @override
  String get teamCoversSubtitle => 'Capas privadas. Não estão no catálogo: só a equipa as pode escolher, e todos as veem no seu perfil.';

  @override
  String get settingsStyleSection => 'Estilo';

  @override
  String get whatsNewTitle => 'Conheça o Secretly 1.9';

  @override
  String get whatsNewSubtitle => 'Mais rápido, mais silencioso e ainda mais profissional.';

  @override
  String get whatsNewOpen => 'Novidades';

  @override
  String get whatsNewLater => 'Mais tarde';

  @override
  String get whatsNewHeader => 'Novidades da 1.9';

  @override
  String get whatsNewNext => 'Seguinte';

  @override
  String get whatsNewStart => 'Começar';

  @override
  String get whatsNewClose => 'Fechar';

  @override
  String get whatsNewCard1Title => 'Direto da notificação';

  @override
  String get whatsNewCard1Body => 'Toque numa notificação — o chat abre na primeira mensagem por ler.';

  @override
  String get whatsNewCard2Title => 'Um novo visual';

  @override
  String get whatsNewCard2Body => 'Ilhas, painéis e a barra de pastas — mais calmo e limpo.';

  @override
  String get whatsNewCard3Title => 'O seu estilo';

  @override
  String get whatsNewCard3Body => 'Tema, fundo, balões e ícone — tudo em «Estilo».';

  @override
  String get whatsNewCard4Title => 'Um perfil com vida';

  @override
  String get whatsNewCard4Body => 'Capas e molduras animadas, e um só gesto para entrar no perfil.';

  @override
  String get whatsNewCard5Title => 'Mensagens';

  @override
  String get whatsNewCard5Body => 'Novo campo de texto, emoji, notas de voz e vídeo, e editor de fotos.';

  @override
  String get whatsNewCard6Title => 'Emoções';

  @override
  String get whatsNewCard6Body => 'Reações que voam e 63 emoji com efeito em ecrã inteiro.';

  @override
  String get whatsNewDemoSender => 'Alice';

  @override
  String get whatsNewDemoMessage => 'Podes ver isto logo à noite?';

  @override
  String get whatsNewDemoNow => 'agora';

  @override
  String get whatsNewSettingsRow => 'Novidades da 1.9';

  @override
  String get penHintSearch => 'Pesquisa por utilizador e contactos';

  @override
  String get penHintStyle => 'Tema, fundo, balões, ícone';

  @override
  String get penHintPanels => 'Transparente ou opaco';

  @override
  String get penHintCovers => 'Capas animadas';

  @override
  String get penHintEmoji => 'Emoji, stickers, GIF';

  @override
  String get penHintReactions => 'Mantenha premido para reagir';

  @override
  String get stickerPremiumPackSafe => 'Cofre secreto';

  @override
  String get stickerPremiumPackPixel => 'Pixel';

  @override
  String get stickerPremiumSubtitle => 'Stickers animados para assinantes Premium';

  @override
  String get stickerPremiumUnlock => 'Desbloquear com Premium';

  @override
  String get stickerPackKids => 'Miúdos';

  @override
  String get meToolArrow => 'Seta';

  @override
  String get desktopMenuCopyImage => 'Copiar imagem';

  @override
  String get desktopMenuCopyFile => 'Copiar ficheiro';

  @override
  String get desktopImageCopied => 'Imagem copiada';

  @override
  String desktopFilesCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ficheiros copiados',
      one: 'Ficheiro copiado',
    );
    return '$_temp0';
  }

  @override
  String get desktopCopyMediaFailed => 'Não foi possível copiar';

  @override
  String get desktopDropFilesTitle => 'Enviar sem compressão';

  @override
  String get desktopDropFilesHint => 'Como ficheiros, na qualidade original';

  @override
  String get desktopDropQuickTitle => 'Enviar rapidamente';

  @override
  String get desktopDropQuickHint => 'Fotos e vídeos, comprimidos';
}

/// The translations for Portuguese, as used in Brazil (`pt_BR`).
class AppLocalizationsPtBr extends AppLocalizationsPt {
  AppLocalizationsPtBr(): super('pt_BR');

  @override
  String get appTitle => 'Secretly';

  @override
  String get starting => 'Iniciando…';

  @override
  String get encrypting => 'Criptografando…';

  @override
  String errorPrefix(Object error) {
    return 'Erro: $error';
  }

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get notificationsSection => 'Notificações';

  @override
  String get languageSection => 'Idioma';

  @override
  String get comingSoon => 'Em breve';

  @override
  String get idsTitle => 'IDs';

  @override
  String get profileIdLabel => 'ID do perfil';

  @override
  String get deviceIdLabel => 'ID do dispositivo';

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
  String get openMyId => 'Abrir meu ID';

  @override
  String get close => 'Fechar';

  @override
  String get tabChats => 'Conversas';

  @override
  String get tabGroups => 'Salas';

  @override
  String get tabContacts => 'Contatos';

  @override
  String get tabProfile => 'Perfil';

  @override
  String get accountSection => 'Conta';

  @override
  String get chatsSection => 'Conversas';

  @override
  String get privacySection => 'Privacidade';

  @override
  String get devicesSection => 'Dispositivos';

  @override
  String get systemSection => 'Sistema';

  @override
  String get languageSystemDefault => 'Padrão do sistema';

  @override
  String languageSystemCurrent(Object language) {
    return 'Sistema ($language)';
  }

  @override
  String get languageChooseAppLanguage => 'Escolher idioma do app';

  @override
  String get languageAvailableWave1 => 'Disponível: inglês, russo, ucraniano, espanhol, português (Brasil), francês e alemão. Você também pode seguir o idioma do sistema.';

  @override
  String get languageMessageTranslation => 'Tradução de mensagens';

  @override
  String get languageShowTranslateButton => 'Mostrar botão Traduzir';

  @override
  String get languageTranslateWholeChats => 'Traduzir conversas inteiras';

  @override
  String get favoritesTitle => 'Favoritos';

  @override
  String get favoritesSubtitle => 'Suas notas pessoais';

  @override
  String get favoritesEmptyTitle => 'Ainda não há favoritos';

  @override
  String get favoritesEmptySubtitle => 'Envie mensagens, arquivos e notas para cá para mantê-los privados nos seus dispositivos.';

  @override
  String get favoritesPersonalNotebookLabel => 'Notas pessoais';

  @override
  String get more => 'Mais';

  @override
  String get stickersRecent => 'Stickers recentes';

  @override
  String get searchStickers => 'Buscar stickers';

  @override
  String get noStickersFound => 'Nenhum sticker encontrado';

  @override
  String get noRecentStickers => 'Seus stickers recentes aparecerão aqui';

  @override
  String get cancelSelection => 'Cancelar seleção';

  @override
  String get chatsTitle => 'Conversas';

  @override
  String get newChat => 'Nova conversa';

  @override
  String get openContactsToStartChat => 'Abra Contatos para iniciar uma conversa';

  @override
  String get noChatsYet => 'Ainda não há conversas';

  @override
  String get openDemoChat => 'Abrir conversa de demonstração';

  @override
  String get archive => 'Arquivar';

  @override
  String get unarchive => 'Desarquivar';

  @override
  String get pin => 'Fixar';

  @override
  String get unpin => 'Desafixar';

  @override
  String get clearHistory => 'Limpar histórico';

  @override
  String archiveHeader(Object count) {
    return 'Arquivo ($count)';
  }

  @override
  String deleteChatsConfirmTitle(Object count) {
    return 'Excluir $count conversa(s)?';
  }

  @override
  String get deleteChatsConfirmBody => 'Isso remove as conversas apenas deste dispositivo.';

  @override
  String clearHistoryConfirmTitle(Object count) {
    return 'Limpar histórico de $count conversa(s)?';
  }

  @override
  String get clearHistoryConfirmBody => 'Isso remove as mensagens apenas deste dispositivo.';

  @override
  String get contactsTitle => 'Contatos';

  @override
  String get contactsTab => 'Contatos';

  @override
  String get requestsTab => 'Solicitações';

  @override
  String get addContact => 'Adicionar contato';

  @override
  String get deleteContact => 'Excluir contato';

  @override
  String get noContactsYet => 'Ainda não há contatos';

  @override
  String get noRequests => 'Nenhuma solicitação';

  @override
  String get secretlyIdLabel => 'Secretly ID';

  @override
  String get secretlyIdHint => 'XXXX-XXXX-...-CHECK';

  @override
  String get nameOptionalLabel => 'Nome (opcional)';

  @override
  String get scanContactQrTitle => 'Escanear QR do contato';

  @override
  String get qrMissingSecretlyId => 'O QR não contém um Secretly ID';

  @override
  String get differentServerTitle => 'Servidor diferente';

  @override
  String differentServerBody(Object qrServer, Object appServer) {
    return 'Este QR pertence a outro servidor.\n\nServidor do QR: $qrServer\nEste app: $appServer\n\nInstale o mesmo APK/servidor nos dois telefones.';
  }

  @override
  String get contactActionProfileNotFound => 'O Secretly ID não foi encontrado neste servidor.';

  @override
  String get contactActionTransportBlocked => 'Esta ação está indisponível porque o app está vinculado a outro servidor.';

  @override
  String get contactActionServiceUnavailable => 'O servidor está indisponível agora. Tente novamente em instantes.';

  @override
  String get contactActionCallsDisabled => 'As chamadas estão desativadas nas configurações de privacidade.';

  @override
  String get contactActionCallsDisabledForContact => 'As chamadas estão desativadas para este contato.';

  @override
  String get callServiceUnavailable => 'O serviço de chamadas está indisponível agora.';

  @override
  String get callAlreadyInProgress => 'Outra chamada já está em andamento.';

  @override
  String get callIceUnavailable => 'A configuração segura da chamada está indisponível agora. Tente novamente em instantes.';

  @override
  String get callPermissionDenied => 'O acesso ao microfone ou à câmera está bloqueado. Permita o acesso e tente novamente.';

  @override
  String get callNegotiationFailed => 'Não foi possível estabelecer a chamada segura. Tente novamente.';

  @override
  String get callConnectionInterrupted => 'A conexão da chamada foi interrompida. Tente novamente.';

  @override
  String get callActionGeneric => 'Não foi possível iniciar a chamada. Tente novamente.';

  @override
  String get callEncryptedBadge => 'Criptografia de ponta a ponta';

  @override
  String get incomingVideoCall => 'Chamada de vídeo recebida';

  @override
  String get incomingVoiceCall => 'Chamada de voz recebida';

  @override
  String get callDecline => 'Recusar';

  @override
  String get callConnectionUnstable => 'Conexão instável';

  @override
  String get callNetworkVeryWeak => 'Sinal de rede muito fraco';

  @override
  String get callNetworkWeak => 'Sinal de rede fraco';

  @override
  String get callEnded => 'Chamada encerrada';

  @override
  String get callReplacedByNewerAttempt => 'A chamada foi substituída por uma tentativa mais recente';

  @override
  String get callDeclined => 'Chamada recusada';

  @override
  String get callYouDeclined => 'Você recusou';

  @override
  String get callNoAnswer => 'Sem resposta';

  @override
  String get callConnectionError => 'Erro de conexão';

  @override
  String get callVideoUnavailable => 'Vídeo indisponível';

  @override
  String get callWaitingForRemoteVideo => 'Aguardando vídeo remoto...';

  @override
  String get callAttachingRemoteVideo => 'Anexando vídeo remoto...';

  @override
  String get callStartingRemoteVideo => 'Iniciando vídeo remoto...';

  @override
  String get callRemoteVideoNotArriving => 'O vídeo remoto não está chegando';

  @override
  String get callRemoteVideoBindFailed => 'Não foi possível vincular o fluxo de vídeo remoto';

  @override
  String get callRemoteVideoNoFrames => 'O vídeo remoto foi anexado, mas os quadros não estão sendo renderizados';

  @override
  String get callMinimize => 'Minimizar';

  @override
  String get callStatusCalling => 'Chamando...';

  @override
  String get callStatusRingingRemote => 'Tocando…';

  @override
  String get callStatusIncoming => 'Recebendo...';

  @override
  String get callStatusConnecting => 'Conectando...';

  @override
  String get callStatusReconnecting => 'Reconectando...';

  @override
  String get callStatusEnded => 'Encerrada';

  @override
  String get callVideoCall => 'Chamada de vídeo';

  @override
  String get callControlMute => 'Silenciar';

  @override
  String get callControlSpeaker => 'Alto-falante';

  @override
  String get callControlCamera => 'Câmera';

  @override
  String get callControlFlip => 'Alternar';

  @override
  String get callControlStop => 'Parar';

  @override
  String get callControlShare => 'Compartilhar';

  @override
  String get callControlEnd => 'Encerrar';

  @override
  String get contactActionGeneric => 'Não foi possível concluir a ação. Tente novamente.';

  @override
  String get notificationTitleRoom => 'Sala';

  @override
  String get notificationTitleRequest => 'Solicitação';

  @override
  String get notificationTitleChat => 'Conversa';

  @override
  String get notificationBodyNewMessage => 'Nova mensagem';

  @override
  String get contactLookupUnavailable => 'A busca está indisponível agora. Tente novamente em instantes.';

  @override
  String addContactFailed(Object error) {
    return 'Falha ao adicionar contato: $error';
  }

  @override
  String deleteContactsConfirmTitle(Object count) {
    return 'Excluir $count contato(s)?';
  }

  @override
  String get deleteContactsConfirmBody => 'As conversas não são excluídas.';

  @override
  String get privacyTitle => 'Privacidade';

  @override
  String get blockedUsersSubtitle => 'Usuários bloqueados não podem entregar mensagens para você (aplicado pelo servidor).';

  @override
  String get noBlockedUsers => 'Nenhum usuário bloqueado';

  @override
  String unblockFailed(Object error) {
    return 'Falha ao desbloquear: $error';
  }

  @override
  String get diagIdentity => 'Identidade';

  @override
  String get diagEndpoints => 'Endpoints';

  @override
  String get diagServerBinding => 'Vinculação ao servidor';

  @override
  String get diagMismatch => 'Incompatibilidade: o perfil pertence a outro servidor. Use Configurações → Redefinir perfil.';

  @override
  String get diagStatus => 'Status';

  @override
  String get diagTimestamps => 'Marcas de tempo';

  @override
  String get diagTips => 'Dicas';

  @override
  String get diagTipsBody => 'Se as mensagens falharem com \"profile not found\":\n1) Verifique se os dois telefones usam o mesmo APK/servidor\n2) Adicione o contato novamente escaneando o QR\n3) Se os endpoints mudaram, use Redefinir perfil\n';

  @override
  String get secretlyUser => 'Usuário do Secretly';

  @override
  String get onlineStatus => 'online';

  @override
  String get edit => 'Editar';

  @override
  String get removePhoto => 'Remover foto';

  @override
  String get profileSectionTitle => 'Perfil';

  @override
  String get myNicknameLabel => 'Meu apelido';

  @override
  String get myNicknameHint => 'ex.: Alex';

  @override
  String get includeNicknameInQr => 'Incluir meu apelido no meu QR';

  @override
  String get includeNicknameInQrSubtitle => 'Desativado por padrão para privacidade. Se ativado, quem escanear poderá atribuir um nome automaticamente a você.';

  @override
  String verifyTitle(Object title) {
    return 'Verificar: $title';
  }

  @override
  String get scanVerifyQrTitle => 'Escanear QR de verificação';

  @override
  String qrBelongsAnotherServer(Object server) {
    return 'O QR pertence a outro servidor: $server';
  }

  @override
  String get qrSecretlyIdMismatch => 'O Secretly ID do QR não corresponde a este contato';

  @override
  String get qrMissingDeviceKeyInfo => 'O QR não contém informações do dispositivo/chave';

  @override
  String get deviceNotCachedTapRefresh => 'Dispositivo não armazenado em cache. Toque em Atualizar primeiro.';

  @override
  String get identityKeyMismatch => 'A identity key não corresponde. Não verifique.';

  @override
  String get verifiedSuccess => 'Verificado ✅';

  @override
  String get refreshKeys => 'Atualizar Keys';

  @override
  String get keysOfflineCannotFetch => 'O serviço Keys está offline. Não é possível obter as chaves do contato agora.';

  @override
  String get devicesLabel => 'Dispositivos';

  @override
  String get noDeviceKeysCachedYet => 'Ainda não há chaves de dispositivos em cache.';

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
  String get unverifiedLower => 'não verificado';

  @override
  String get keysOfflineIdTemporary => 'O serviço Keys está offline. O ID pode ser temporário no modo de desenvolvimento.';

  @override
  String get serverKeysLabel => 'Servidor (Keys)';

  @override
  String get nicknameLabel => 'Apelido';

  @override
  String get identityFingerprintLabel => 'Impressão digital de identidade';

  @override
  String get scanToAddVerifyContact => 'Escaneie para adicionar/verificar este contato';

  @override
  String get mySecretlyId => 'Meu Secretly ID';

  @override
  String get deviceId => 'ID do dispositivo';

  @override
  String get recoveryKit => 'Recovery Kit';

  @override
  String get safeBackupTitle => 'Safe Backup';

  @override
  String get safeBackupSubtitle => 'Safe Backup criptografado armazenado no servidor';

  @override
  String get safeBackupIntro => 'Crie uma cópia criptografada localmente ou no servidor. Você poderá restaurá-la depois a partir de um arquivo ou Secretly ID.';

  @override
  String get safeBackupUploadNow => 'Enviar backup agora';

  @override
  String get safeBackupRestoreFromServer => 'Restaurar do servidor';

  @override
  String get safeBackupRestoreTitle => 'Restaurar do backup no servidor';

  @override
  String get safeBackupRestoreConfirmTitle => 'Restaurar conta?';

  @override
  String get safeBackupRestoreConfirmBody => 'Isso removerá conversas/contatos locais deste dispositivo e restaurará a conta a partir do backup selecionado. O app será reiniciado automaticamente.';

  @override
  String get safeBackupUploaded => 'Backup enviado';

  @override
  String get safeBackupUploadFailed => 'Falha ao enviar backup';

  @override
  String safeBackupUploadFailedWithError(Object error) {
    return 'Falha ao enviar backup: $error';
  }

  @override
  String get safeBackupNotFound => 'Nenhum backup no servidor foi encontrado para este Secretly ID';

  @override
  String get exportRecoveryKit => 'Exportar Recovery Kit';

  @override
  String get exportRecoveryKitSubtitle => 'QR criptografado para recuperação da conta';

  @override
  String get restoreRecoveryKit => 'Restaurar pelo Recovery Kit';

  @override
  String get restoreRecoveryKitSubtitle => 'Apaga os dados locais e restaura este Secretly ID';

  @override
  String get recoveryPasswordTitle => 'Senha do Recovery Kit';

  @override
  String get password => 'Senha';

  @override
  String get confirmPassword => 'Confirmar senha';

  @override
  String get export => 'Exportar';

  @override
  String get scanQr => 'Escanear QR';

  @override
  String get invalidRecoveryKit => 'Recovery Kit inválido';

  @override
  String get wrongPassword => 'Senha incorreta';

  @override
  String get restoreConfirmTitle => 'Restaurar conta?';

  @override
  String get restoreConfirmBody => 'Isso removerá conversas/contatos locais deste dispositivo e restaurará a conta pelo Recovery Kit.';

  @override
  String get restore => 'Restaurar';

  @override
  String get darkTheme => 'Tema escuro';

  @override
  String get darkThemeSubtitle => 'Usar o mesmo tom de destaque no modo escuro.';

  @override
  String get blockUnverified => 'Bloquear envio para contatos não verificados';

  @override
  String get blockUnverifiedSubtitle => 'Modo estrito: em conversas individuais, enviar apenas a contatos cujas chaves você mesmo conferiu. Não se aplica a grupos.';

  @override
  String get blockedUsers => 'Usuários bloqueados';

  @override
  String get resetProfile => 'Redefinir perfil';

  @override
  String get resetProfileSubtitle => 'Corrige incompatibilidade de servidor/conta criando um novo Secretly ID';

  @override
  String get resetProfileDialogTitle => 'Redefinir perfil?';

  @override
  String get resetProfileDialogBody => 'Isso removerá conversas/contatos/solicitações locais deste dispositivo e criará um novo Secretly ID.\n\nUse isto quando você trocar de APK/servidor e as mensagens começarem a falhar.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get ok => 'OK';

  @override
  String get add => 'Adicionar';

  @override
  String get delete => 'Excluir';

  @override
  String get clear => 'Limpar';

  @override
  String get block => 'Bloquear';

  @override
  String get unblock => 'Desbloquear';

  @override
  String get accept => 'Aceitar';

  @override
  String get verify => 'Verificar';

  @override
  String get menu => 'Menu';

  @override
  String get search => 'Buscar';

  @override
  String get queryLabel => 'Consulta';

  @override
  String get messageHint => 'Mensagem';

  @override
  String get notificationActionMarkRead => 'Marcar como lida';

  @override
  String get addCaption => 'Adicionar legenda';

  @override
  String get uploadCanceled => 'Envio cancelado';

  @override
  String get attachmentFinalizeTimeout => 'A rede está instável: o envio terminou, mas a confirmação expirou. Tente novamente.';

  @override
  String get attachmentTransferUnavailable => 'Não foi possível transferir o anexo agora. Verifique internet/servidor e tente novamente.';

  @override
  String get startupRetry => 'Tentar de novo';

  @override
  String get onboardingBackupLater => 'O backup ainda não está ativado — seu perfil ainda está sendo criado. Ative-o depois nas Configurações.';

  @override
  String get keepMediaTitle => 'Manter mídia no dispositivo';

  @override
  String get keepMediaForever => 'Sempre';

  @override
  String get keepMediaMonth => '1 mês';

  @override
  String get keepMediaWeek => '1 semana';

  @override
  String get keepMediaHint => 'Fotos, vídeos e arquivos baixados mais antigos são removidos do celular. As mensagens ficam; o que não está mais no servidor (mais de 7 dias) e o que você enviou é removido de vez.';

  @override
  String get chatMediaTitle => 'Mídia por conversa';

  @override
  String get chatMediaShow => 'Calcular por conversa';

  @override
  String chatMediaFilesCount(int count) {
    return '$count arquivos';
  }

  @override
  String get chatMediaDeleteTitle => 'Excluir a mídia da conversa?';

  @override
  String get chatMediaDeleteBody => 'Fotos, vídeos e arquivos baixados desta conversa serão removidos do celular; as mensagens ficam. O que ainda estiver no servidor (até 7 dias) poderá ser baixado de novo; o resto — o que você enviou e o mais antigo — será removido de vez.';

  @override
  String get chatMediaDeleteConfirm => 'Excluir';

  @override
  String get chatMediaEmpty => 'Não há mídia baixada nas conversas';

  @override
  String galleryShowMore(int count) {
    return 'Mostrar mais (faltam $count)';
  }

  @override
  String get autoDownloadCellularTitle => 'Download automático nos dados móveis';

  @override
  String get autoDownloadEverything => 'Tudo';

  @override
  String get autoDownloadUpTo15Mb => 'Fotos, vídeos e arquivos de até 15 MB';

  @override
  String get autoDownloadPhotosOnly => 'Só fotos';

  @override
  String get autoDownloadNothing => 'Nada além de mensagens de voz';

  @override
  String get autoDownloadHint => 'No Wi-Fi, tudo é baixado. O que ficar adiado será baixado quando você estiver no Wi-Fi ou ao abrir. Os arquivos ficam no servidor por 7 dias.';

  @override
  String get uploadNotSentTapToRetry => 'Não enviado — toque para tentar de novo';

  @override
  String get uploadRetry => 'Tentar de novo';

  @override
  String get attachmentExpiredOnServer => 'O arquivo não está mais no servidor: ele fica guardado por 7 dias.';

  @override
  String get attachmentServerRejectedSize => 'O arquivo é grande demais para o servidor. Envie um menor ou divida-o.';

  @override
  String get attachmentServerStorageFull => 'O servidor está com pouco espaço agora. Tente mais tarde.';

  @override
  String get attachmentUploadQuotaExceeded => 'Você atingiu o limite de armazenamento de arquivos. Os arquivos ficam guardados por 7 dias — tente mais tarde.';

  @override
  String get attachmentSendUnavailable => 'O envio de anexos ainda não está pronto. Tente novamente.';

  @override
  String get attachmentContactSyncPending => 'Aguardando sincronização da identidade do contato. Peça ao contato para enviar mais uma mensagem e tente novamente.';

  @override
  String get attachmentContactBlocked => 'Este contato está bloqueado.';

  @override
  String get attachmentRecipientNotFound => 'O perfil do destinatário não foi encontrado neste servidor. Verifique o Secretly ID e confirme se os dois dispositivos usam o mesmo servidor.';

  @override
  String get attachmentRecipientNoDevices => 'O destinatário ainda não tem dispositivos registrados. Peça ao contato para abrir o Secretly e tente novamente.';

  @override
  String get attachmentNoDeliverableDevices => 'Não foi possível entregar o anexo a nenhum dispositivo do destinatário. Tente novamente.';

  @override
  String get attachmentActionGeneric => 'Não foi possível enviar o anexo. Tente novamente.';

  @override
  String get send => 'Enviar';

  @override
  String get attach => 'Anexar';

  @override
  String get photo => 'Foto';

  @override
  String get video => 'Vídeo';

  @override
  String get file => 'Arquivo';

  @override
  String get music => 'Música';

  @override
  String get attachment => 'Anexo';

  @override
  String get downloading => 'Baixando…';

  @override
  String downloadFailed(Object error) {
    return 'Falha no download: $error';
  }

  @override
  String savedTo(Object path) {
    return 'Salvo em: $path';
  }

  @override
  String get noMessagesYet => 'Ainda não há mensagens';

  @override
  String get decrypting => 'Descriptografando…';

  @override
  String get uploading => 'Enviando…';

  @override
  String get uploadTimedOut => 'O envio excedeu o tempo limite. Verifique internet/servidor e tente novamente.';

  @override
  String uploadingBytes(Object sent, Object total) {
    return 'Enviados $sent / $total bytes';
  }

  @override
  String get requestsInfo => 'Esta conversa está em Solicitações. Aceite para responder ou bloqueie para ignorar.';

  @override
  String get verifyRequired => 'Verificação obrigatória';

  @override
  String get verifyContact => 'Verificar contato';

  @override
  String get muteNotifications => 'Silenciar notificações';

  @override
  String get unmuteNotifications => 'Ativar notificações';

  @override
  String get setContactPhoto => 'Definir foto do contato';

  @override
  String get removeContactPhoto => 'Remover foto do contato';

  @override
  String get blockUser => 'Bloquear usuário';

  @override
  String get unblockUser => 'Desbloquear usuário';

  @override
  String get deleteChat => 'Excluir conversa';

  @override
  String get missingRecipient => 'Destinatário ausente';

  @override
  String get contactNotVerified => 'O código de segurança mudou. Confira-o para continuar a escrever.';

  @override
  String get safetyNumberChangedTitle => 'O código de segurança mudou';

  @override
  String get safetyNumberChangedBody => 'Você já tinha conferido o código deste contato. Agora as chaves são novas — costuma acontecer depois de reinstalar o app ou trocar de telefone. A conversa continua criptografada de qualquer forma. Compare o código de novo se quiser ter certeza de que ainda é a mesma pessoa.';

  @override
  String get safetyNumberStrictBody => 'Você ativou “Bloquear envio a não verificados”. Compare o código deste contato para enviar mensagens.';

  @override
  String get sendAnyway => 'Enviar mesmo assim';

  @override
  String get alsoDeleteChat => 'Excluir conversa também';

  @override
  String get unblockUserConfirmTitle => 'Desbloquear usuário?';

  @override
  String get blockUserConfirmTitle => 'Bloquear usuário?';

  @override
  String get deleteChatConfirmTitle => 'Excluir conversa?';

  @override
  String get deleteChatConfirmBody => 'Isso remove a conversa apenas deste dispositivo.';

  @override
  String attachFailed(Object error) {
    return 'Falha ao anexar: $error';
  }

  @override
  String sendFailed(Object error) {
    return 'Falha ao enviar: $error';
  }

  @override
  String actionFailed(Object error) {
    return 'Falha na ação: $error';
  }

  @override
  String get roomPolicyNotMember => 'Você não é mais participante desta sala.';

  @override
  String get roomPolicyAdminsOnly => 'Apenas proprietários e administradores da sala podem fazer isso.';

  @override
  String get roomPolicyTextMessagesDisabled => 'Seu papel não pode enviar mensagens de texto nesta sala.';

  @override
  String get roomPolicyMediaDisabled => 'Seu papel não pode enviar mídia nesta sala.';

  @override
  String get roomPolicyReactionsDisabled => 'As reações estão desativadas nesta sala.';

  @override
  String get roomPolicyReactionNotAllowed => 'Esta reação não é permitida nesta sala.';

  @override
  String get roomPolicyPinDenied => 'Apenas administradores podem fixar mensagens nesta sala.';

  @override
  String get roomPolicyAddMembersDenied => 'Apenas administradores podem adicionar participantes a esta sala.';

  @override
  String get roomPolicyChangeInfoDenied => 'Apenas administradores podem alterar o perfil do grupo.';

  @override
  String roomPolicySlowMode(Object seconds) {
    return 'O modo lento está ativado. Tente novamente em ${seconds}s.';
  }

  @override
  String get noMatches => 'Nenhum resultado';

  @override
  String attachmentTooLarge(Object mb) {
    return 'O anexo é grande demais ($mb MB).';
  }

  @override
  String get attachmentFileMissing => 'O arquivo não está mais disponível.';

  @override
  String foundPrefix(Object hit) {
    return 'Encontrado: $hit';
  }

  @override
  String get contactDetailsChat => 'Conversa';

  @override
  String get contactDetailsSound => 'Som';

  @override
  String get contactDetailsCall => 'Chamada';

  @override
  String get contactDetailsVideo => 'Vídeo';

  @override
  String get contactDetailsUsernameLabel => 'Nome de usuário';

  @override
  String get contactDetailsAddToContacts => 'Adicionar aos contatos';

  @override
  String get contactDetailsMediaTab => 'Mídia';

  @override
  String get contactDetailsFilesTab => 'Arquivos';

  @override
  String get contactDetailsNoMedia => 'Sem mídia';

  @override
  String get contactDetailsNoFiles => 'Sem arquivos';

  @override
  String get contactDetailsStatusRecently => 'visto recentemente';

  @override
  String contactDetailsStatusAt(Object time) {
    return 'visto às $time';
  }

  @override
  String get contactDetailsAutoDelete => 'Exclusão automática';

  @override
  String get contactDetailsShareContact => 'Compartilhar contato';

  @override
  String get contactDetailsEditContact => 'Editar contato';

  @override
  String get contactDetailsDeleteContact => 'Excluir contato';

  @override
  String get contactDetailsSendGift => 'Enviar presente';

  @override
  String get contactDetailsStartSecretChat => 'Iniciar conversa secreta';

  @override
  String get contactDetailsCreateShortcut => 'Criar atalho';

  @override
  String get contactDetailsNameLabel => 'Nome';

  @override
  String get contactDetailsSave => 'Salvar';

  @override
  String get contactDetailsDeleteConfirmTitle => 'Excluir contato?';

  @override
  String get contactAutoDeleteOff => 'Desativado';

  @override
  String get contactAutoDelete1Day => '24 horas';

  @override
  String get contactAutoDelete7Days => '7 dias';

  @override
  String get contactAutoDelete30Days => '30 dias';

  @override
  String get contactEditTitle => 'Editar contato';

  @override
  String get contactEditDone => 'CONCLUÍDO';

  @override
  String get contactEditNameLabel => 'Nome';

  @override
  String get contactEditAssignEmoji => 'Atribuir emoji';

  @override
  String get contactEditClearEmoji => 'Limpar emoji';

  @override
  String get contactEditSetPhoto => 'Definir foto';

  @override
  String get chatMenuReply => 'Responder';

  @override
  String get chatMenuCopy => 'Copiar';

  @override
  String get chatMenuForward => 'Encaminhar';

  @override
  String get chatMenuPin => 'Fixar';

  @override
  String get chatMenuDelete => 'Excluir';

  @override
  String get reset => 'Redefinir';

  @override
  String get diagnostics => 'Diagnóstico';

  @override
  String get diagnosticsSubtitle => 'Status, vinculação, marcas de tempo';

  @override
  String get sendLater => 'Enviar mais tarde';

  @override
  String get sendSilently => 'Enviar sem som';

  @override
  String scheduledSendToday(Object time) {
    return 'Enviar hoje às $time';
  }

  @override
  String scheduledSendOn(Object date, Object time) {
    return 'Enviar em $date às $time';
  }

  @override
  String get repeatNever => 'Nunca';

  @override
  String get repeat => 'Repetir';

  @override
  String get onboardingBackTooltip => 'Voltar';

  @override
  String get onboardingWelcomeTitle => 'Bem-vindo!';

  @override
  String get onboardingWelcomeSubtitle => 'Um mensageiro de nova geração.\nPrivacidade desde a concepção.';

  @override
  String get onboardingCreateAccount => 'Criar nova conta';

  @override
  String get onboardingAlreadyHaveAccount => 'Já tenho uma conta';

  @override
  String get onboardingFeatureE2eTitle => 'Criptografia E2E';

  @override
  String get onboardingFeatureE2eBody => 'As mensagens são criptografadas no seu dispositivo. Só você tem as chaves.';

  @override
  String get onboardingFeaturePrivacyTitle => 'Sem dados pessoais';

  @override
  String get onboardingFeaturePrivacyBody => 'Sem número de telefone. Sem vínculo com dados pessoais.';

  @override
  String get onboardingFeatureRelayTitle => 'O servidor não lê';

  @override
  String get onboardingFeatureRelayBody => 'O servidor apenas encaminha mensagens criptografadas e as apaga após a entrega.';

  @override
  String get onboardingProfileTitle => 'Seu perfil';

  @override
  String get onboardingProfileSubtitle => 'Como outros usuários verão você';

  @override
  String get onboardingProfileNameSection => 'Nome do perfil';

  @override
  String get onboardingProfileNameHint => 'Seu nome ou apelido';

  @override
  String get onboardingNotificationsSection => 'Notificações';

  @override
  String get onboardingMessageNotificationsTitle => 'Notificações de mensagens';

  @override
  String get onboardingMessageNotificationsSubtitle => 'Receber notificações push do Secretly';

  @override
  String get onboardingIncomingCallsTitle => 'Chamadas recebidas';

  @override
  String get onboardingIncomingCallsSubtitle => 'Aceitar chamadas de contatos';

  @override
  String get continueAction => 'Continuar';

  @override
  String get onboardingBackupSaveFailed => 'Não foi possível salvar as configurações do backup';

  @override
  String get backupPasswordRequirements => 'Use pelo menos 8 caracteres ASCII, uma letra maiúscula e um caractere especial. Sem espaços no começo ou no fim.';

  @override
  String backupPasswordTooShort(Object minLength) {
    return 'A senha deve ter pelo menos $minLength caracteres.';
  }

  @override
  String backupPasswordTooLong(Object maxLength) {
    return 'A senha não deve ter mais de $maxLength caracteres.';
  }

  @override
  String get backupPasswordNonAscii => 'Use apenas letras latinas, dígitos e símbolos ASCII.';

  @override
  String get backupPasswordOuterWhitespace => 'Remova espaços no começo ou no fim da senha.';

  @override
  String get backupPasswordMissingUppercase => 'Adicione pelo menos uma letra maiúscula A-Z.';

  @override
  String get backupPasswordMissingSpecial => 'Adicione pelo menos um caractere especial, como !, # ou ?.';

  @override
  String get onboardingBackupPasswordTitle => 'Senha do backup';

  @override
  String get onboardingPasswordsDoNotMatch => 'As senhas não coincidem';

  @override
  String get onboardingBackupTitle => 'Cópias de segurança';

  @override
  String get onboardingBackupSubtitle => 'Proteja as suas conversas contra perda de dados.\nMesmo ao mudar de dispositivo.';

  @override
  String get onboardingAutoBackupSection => 'Cópia automática';

  @override
  String get onboardingAutoBackupTitle => 'Cópia automática';

  @override
  String get onboardingAutoBackupSubtitle => 'Guardar automaticamente uma cópia de segurança';

  @override
  String get onboardingStorageTypeSection => 'Tipo de armazenamento';

  @override
  String get onboardingBackupMediaTitle => 'Fazer backup de mídia';

  @override
  String get onboardingBackupMediaSubtitle => 'Fotos, vídeos, arquivos e avatares entram apenas em backups locais';

  @override
  String get onboardingFrequencySection => 'Frequência';

  @override
  String get onboardingEnterSecretly => 'Entrar no Secretly';

  @override
  String get onboardingSkipBackup => 'Pular configuração do backup';

  @override
  String get onboardingSecretlyIdCopied => 'Secretly ID copiado';

  @override
  String get onboardingRegistrationCompleteTitle => 'Cadastro concluído';

  @override
  String get onboardingRegistrationCompleteSubtitle => 'Salve seu Secretly ID agora. Você vai precisar dele para restaurar a conta e o backup em um novo dispositivo.';

  @override
  String get onboardingYourSecretlyId => 'Seu Secretly ID';

  @override
  String get onboardingCopyId => 'Copiar ID';

  @override
  String get onboardingRecoveryWarning => 'Sem o Secretly ID e a senha do backup, será impossível restaurar o backup do servidor. Salve o ID em um local seguro e não esqueça a senha.';

  @override
  String get onboardingStorageCloud => 'Nuvem';

  @override
  String get onboardingStorageCloudSubtitle => 'No servidor Secretly';

  @override
  String get onboardingStorageLocal => 'Local';

  @override
  String get onboardingStorageLocalSubtitle => 'Neste dispositivo';

  @override
  String get onboardingInterval6Hours => '6 horas';

  @override
  String get onboardingInterval12Hours => '12 horas';

  @override
  String get onboardingIntervalEveryDay => 'Todos os dias';

  @override
  String get onboardingIntervalEvery3Days => 'A cada 3 dias';

  @override
  String get onboardingIntervalWeekly => 'Uma vez por semana';

  @override
  String get onboardingBackupLocalCandidate => 'Cópia local do Secretly';

  @override
  String get onboardingDownloads => 'Downloads';

  @override
  String get onboardingDeviceFolder => 'Pasta do dispositivo';

  @override
  String get onboardingNoBackupsFound => 'Nenhum backup encontrado neste dispositivo';

  @override
  String get onboardingFoundBackups => 'Cópias encontradas';

  @override
  String get onboardingNoBackupsFoundBody => 'O Secretly verificou os backups locais do app e a pasta Downloads. Se o arquivo estiver em outro lugar, escolha manualmente.';

  @override
  String get chooseManually => 'Escolher manualmente';

  @override
  String get onboardingChooseBackupFileTitle => 'Escolha um arquivo de backup do Secretly';

  @override
  String get onboardingReadBackupFailed => 'Não foi possível ler o arquivo de backup';

  @override
  String get onboardingServerBackupNotFound => 'O backup não foi encontrado no servidor';

  @override
  String get onboardingRestoreThisBackupTitle => 'Restaurar este backup?';

  @override
  String get onboardingRestoreThisBackupBody => 'Os dados locais atuais neste dispositivo serão substituídos.';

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
    return 'Mensagens: $count';
  }

  @override
  String onboardingChatsSummary(Object count) {
    return 'Chats: $count';
  }

  @override
  String onboardingMediaFilesSummary(Object count) {
    return 'Arquivos de mídia: $count';
  }

  @override
  String get onboardingBrokenBackup => 'Arquivo de backup danificado ou inválido';

  @override
  String get onboardingRestoreFailed => 'Falha ao restaurar. Tente novamente.';

  @override
  String get onboardingRestoreLoginTitle => 'Entrar na sua conta';

  @override
  String get onboardingRestoreLoginSubtitle => 'Restaure conversas e definições\na partir de uma cópia criada anteriormente.';

  @override
  String get onboardingRestoreMediaSubtitle => 'Para futuros backups locais: fotos, vídeos, arquivos e avatares serão adicionados somente se isso estiver ativado.';

  @override
  String get onboardingRestoreFromCloudTitle => 'Da nuvem Secretly';

  @override
  String get onboardingRestoreFromCloudSubtitle => 'Digite o Secretly ID e a senha do backup; os dados serão baixados do servidor';

  @override
  String get onboardingRestoreFromDeviceTitle => 'Encontrar backup neste dispositivo';

  @override
  String get onboardingRestoreFromDeviceSubtitle => 'O Secretly verificará automaticamente backups locais e Downloads';

  @override
  String get onboardingRestoring => 'Restaurando...';

  @override
  String get onboardingRestoreFromServerTitle => 'Restaurar do servidor';

  @override
  String get callRecordOutgoingVideoCall => 'Videochamada enviada';

  @override
  String get callRecordOutgoingCall => 'Chamada enviada';

  @override
  String get callRecordIncomingVideoCall => 'Videochamada recebida';

  @override
  String get callRecordIncomingCall => 'Chamada recebida';

  @override
  String get callRecordMissedCall => 'Chamada perdida';

  @override
  String get callRecordDeclinedCall => 'Chamada recusada';

  @override
  String get callRecordBusy => 'Ocupado';

  @override
  String get callRecordFailed => 'Falha na chamada';

  @override
  String get callRecordCanceled => 'Chamada cancelada';

  @override
  String get callRecordNoAnswer => 'Sem resposta';

  @override
  String get callRecordOngoing => 'Chamada em andamento';

  @override
  String get safeBackupInvalidBackup => 'Backup do Secretly inválido';

  @override
  String get recoveryKitPrepareFailed => 'Não foi possível preparar um Recovery Kit neste dispositivo.';

  @override
  String safeBackupPreviewProfileId(String profileId) {
    return 'ID no Secretly: $profileId';
  }

  @override
  String safeBackupPreviewContacts(int count) {
    return 'Contatos: $count';
  }

  @override
  String safeBackupPreviewServer(String server) {
    return 'Servidor: $server';
  }

  @override
  String get safeBackupPreviewTitle => 'Pré-visualização do backup:';

  @override
  String get safeBackupSavedToFiles => 'Backup salvo';

  @override
  String get safeBackupExportCanceled => 'Exportação do backup cancelada';

  @override
  String safeBackupExportFailed(Object error) {
    return 'Falha ao exportar o backup: $error';
  }

  @override
  String get safeBackupCreateDialogTitle => 'Criar backup';

  @override
  String get safeBackupServerDestination => 'Backup no servidor';

  @override
  String get safeBackupLocalDestination => 'Backup local';

  @override
  String get safeBackupRestoreDialogTitle => 'Restaurar backup';

  @override
  String get safeBackupRestoreFromDevice => 'Restaurar do dispositivo';

  @override
  String get safeBackupDownloadsLocation => 'Downloads';

  @override
  String get safeBackupDeviceFolderLocation => 'Pasta do dispositivo';

  @override
  String get safeBackupChooseManualHint => 'O Secretly verificou automaticamente os backups locais do app e a pasta Downloads. Se o arquivo estiver em outro lugar, você pode escolhê-lo manualmente.';

  @override
  String get safeBackupChooseManually => 'Escolher manualmente';

  @override
  String safeBackupReadFileFailed(Object error) {
    return 'Não foi possível ler o arquivo de backup: $error';
  }

  @override
  String get safeBackupFrequencyTitle => 'Frequência de salvamento';

  @override
  String get saveAction => 'Salvar';

  @override
  String get safeBackupEnableAutoTitle => 'Ativar backup automático';

  @override
  String get safeBackupEnableAutoSubtitle => 'Roda no app quando há conexão; criptografado com sua senha';

  @override
  String get safeBackupUploadToServer => 'Enviar ao servidor';

  @override
  String get safeBackupSaveOnDevice => 'Salvar neste dispositivo';

  @override
  String get safeBackupPasswordConfigured => 'Senha do backup automático: configurada';

  @override
  String get safeBackupPasswordNotSet => 'Senha do backup automático: não definida';

  @override
  String get safeBackupPasswordSaved => 'Senha do backup automático salva';

  @override
  String genericFailed(Object error) {
    return 'Falha: $error';
  }

  @override
  String get safeBackupSetPassword => 'Definir senha';

  @override
  String get safeBackupPasswordRemoved => 'Senha do backup automático removida';

  @override
  String get safeBackupClearPassword => 'Limpar senha';

  @override
  String get safeBackupRunRequested => 'Backup automático solicitado';

  @override
  String get safeBackupRunNow => 'Executar backup automático agora';

  @override
  String safeBackupLastAutoBackup(String time) {
    return 'Último backup automático: $time';
  }

  @override
  String get safeBackupLastAutoBackupNever => 'Último backup automático: nunca';

  @override
  String safeBackupLastDeviceBackup(String time) {
    return 'Último backup do dispositivo: $time';
  }

  @override
  String safeBackupLastAutoBackupError(Object error) {
    return 'Erro do backup automático: $error';
  }

  @override
  String get securityScopeAppObject => 'o app';

  @override
  String get securityScopePersonalObject => 'conversas pessoais';

  @override
  String get securityUnlockAppTitle => 'Desbloqueie o app';

  @override
  String get securityUnlockPersonalTitle => 'Desbloqueie as conversas pessoais';

  @override
  String get securityUnlockFingerprintAutoSubtitle => 'O desbloqueio por impressão digital começa automaticamente. Se necessário, use sua senha abaixo.';

  @override
  String get securityUnlockBiometricPatternAutoSubtitle => 'A biometria nativa começa automaticamente primeiro. Se necessário, use seu padrão abaixo.';

  @override
  String get securityUnlockNativeSubtitle => 'Confirme o acesso com a autenticação nativa do dispositivo.';

  @override
  String securityUnlockPasswordSubtitle(String scopeName) {
    return 'Digite sua senha para abrir $scopeName.';
  }

  @override
  String securityUnlockPatternSubtitle(String scopeName) {
    return 'Desenhe seu padrão para acessar $scopeName.';
  }

  @override
  String get securityUnlockBiometricSubtitle => 'Confirme sua identidade com a autenticação nativa do dispositivo.';

  @override
  String get securityUnlockAppBiometricReason => 'Autentique-se para desbloquear o app';

  @override
  String get securityUnlockPersonalBiometricReason => 'Autentique-se para abrir as conversas pessoais';

  @override
  String get securityUnlockPasswordMismatch => 'A senha não corresponde. Tente novamente.';

  @override
  String get securityUnlockPatternMismatch => 'O padrão não corresponde.';

  @override
  String get securityUnlockNativeIncomplete => 'A autenticação nativa não foi concluída.';

  @override
  String get securityPasswordContinueHint => 'Digite sua senha para continuar';

  @override
  String get securityUseFingerprint => 'Usar impressão digital';

  @override
  String get securityUsePassword => 'Usar senha';

  @override
  String get securityClearPattern => 'Limpar padrão';

  @override
  String get securityConnectFourDots => 'Conecte pelo menos 4 pontos.';

  @override
  String get securityPasswordMinFourChars => 'Use pelo menos 4 caracteres.';

  @override
  String get securityPasswordsMismatchFull => 'As senhas não correspondem.';

  @override
  String securityPasswordSetupTitle(String scopeName) {
    return 'Senha para $scopeName';
  }

  @override
  String get securityPasswordSetupDescription => 'A senha é armazenada apenas no cofre seguro do dispositivo.';

  @override
  String get securityNewPassword => 'Nova senha';

  @override
  String get securityRepeatPassword => 'Repita a senha';

  @override
  String get securitySavePassword => 'Salvar senha';

  @override
  String get securityPatternSetupInstruction => 'Desenhe um padrão com pelo menos 4 pontos.';

  @override
  String get securityPatternSetupRepeat => 'Repita o padrão para confirmar.';

  @override
  String get securityPatternMinFourDots => 'Use pelo menos 4 pontos.';

  @override
  String get securityPatternMismatchStartOver => 'Os padrões não correspondem. Comece novamente.';

  @override
  String securityPatternSetupTitle(String scopeName) {
    return 'Padrão para $scopeName';
  }

  @override
  String get securityStartOver => 'Começar novamente';

  @override
  String get securityTitle => 'Segurança';

  @override
  String get securityNativeAuthentication => 'Autenticação nativa';

  @override
  String get securityReady => 'Pronto';

  @override
  String get securityUnavailable => 'Indisponível';

  @override
  String get securityNativeAvailableDescription => 'Usada para Face ID, impressão digital e autenticação nativa do dispositivo.';

  @override
  String get securityNativeUnavailableDescription => 'A biometria ou autenticação nativa do dispositivo não está disponível agora.';

  @override
  String get securityAppLockTitle => 'Bloqueio do app';

  @override
  String get securityAppLockDescription => 'Protege a entrada no app e pode bloquear novamente quando o app é ocultado.';

  @override
  String get securityPersonalChatsTitle => 'Conversas pessoais';

  @override
  String get securityPersonalChatsDescription => 'Protege a seção Pessoal oculta e a entrada direta em conversas pessoais.';

  @override
  String get securityAuthEnableAppLockReason => 'Autentique-se para ativar o bloqueio do app';

  @override
  String get securityAuthChangeSettingsReason => 'Autentique-se para alterar as configurações de segurança';

  @override
  String get securityAuthProtectPersonalReason => 'Autentique-se para proteger conversas pessoais';

  @override
  String get securityAuthChangePersonalReason => 'Autentique-se para alterar a proteção das conversas pessoais';

  @override
  String get securityNativeUnavailableError => 'A autenticação nativa não está disponível neste dispositivo.';

  @override
  String get securityBiometricCancelled => 'A confirmação biométrica foi cancelada.';

  @override
  String get securityProtectionMode => 'Modo de proteção';

  @override
  String get securityProtectionModeSubtitle => 'Escolha como o acesso deve ser protegido.';

  @override
  String get securityProtectionModeDescription => 'Senhas e padrões são armazenados apenas como hashes fortes no secure storage. A biometria usa a tela nativa do sistema.';

  @override
  String get securityProtectionOff => 'Desativado';

  @override
  String get securityProtectionOffDescription => 'Acesso sem proteção extra.';

  @override
  String get securityPasswordModeDescription => 'Uma senha dedicada para desbloquear o acesso.';

  @override
  String get securityPatternModeTitle => 'Padrão';

  @override
  String get securityPatternModeDescription => 'Um padrão de pontos semelhante ao bloqueio do Android.';

  @override
  String get securityNativePromptDescription => 'A tela nativa de Face ID, impressão digital ou autenticação do sistema do dispositivo.';

  @override
  String get securityRelockAfterHidden => 'Bloquear novamente quando o app for ocultado';

  @override
  String get securityRelockAfterHiddenDescription => 'Se desativado, a proteção só volta após reiniciar totalmente o app.';

  @override
  String get securityGracePeriod => 'Período antes de bloquear novamente';

  @override
  String get securityGraceUnavailable => 'Indisponível enquanto o bloqueio em segundo plano estiver desativado.';

  @override
  String securityAllowQuickUnlockWith(String method) {
    return 'Permitir desbloqueio rápido com $method';
  }

  @override
  String get securityQuickUnlockSubtitle => 'Mantém a senha ou o padrão como principal método reserva.';

  @override
  String get securityChangePassword => 'Alterar senha';

  @override
  String get securityChangePattern => 'Alterar padrão';

  @override
  String get securityChangeCredentialSubtitle => 'A proteção atual será atualizada assim que o novo segredo for confirmado.';

  @override
  String get securityProtectionActivated => 'A proteção foi ativada imediatamente.';

  @override
  String get securityLockNow => 'Bloquear agora';

  @override
  String get securitySaveChanges => 'Salvar alterações';

  @override
  String get securityGraceImmediately => 'Imediatamente';

  @override
  String securityGraceAfterSeconds(int seconds) {
    return 'Depois de $seconds s';
  }

  @override
  String securityGraceAfterMinutes(int minutes) {
    return 'Depois de $minutes min';
  }

  @override
  String get securityStatusLocked => 'Bloqueado';

  @override
  String get securityStatusUnlocked => 'Desbloqueado';

  @override
  String get securityAfterHide => 'Ao ocultar';

  @override
  String securityGracePill(int seconds) {
    return 'Espera $seconds s';
  }

  @override
  String get securityNoProtection => 'Sem proteção';

  @override
  String get securityNativeBiometrics => 'Biometria nativa';

  @override
  String get securityBiometricFaceFingerprint => 'Face ID / impressão digital';

  @override
  String get securityBiometricFingerprint => 'Impressão digital';

  @override
  String get securityBiometricNativeDeviceAuthentication => 'Autenticação nativa do dispositivo';

  @override
  String get devicesLinkOpenFailed => 'Não foi possível abrir o link no navegador.';

  @override
  String get devicesDesktopDescriptionPrefix => 'Você pode entrar no ';

  @override
  String get devicesDesktopAppLink => 'app Secretly para desktop';

  @override
  String get devicesDesktopDescriptionSuffix => ' usando um código QR.';

  @override
  String get devicesFailureTransportBlocked => 'O transporte está bloqueado para o servidor atual. Coloque telefone e desktop no mesmo servidor e tente novamente.';

  @override
  String get devicesFailureIdentityNotServerBacked => 'A identidade do desktop ainda não está registrada no servidor. Tente novamente em alguns segundos.';

  @override
  String get devicesFailureProfileUnavailable => 'O perfil do desktop ainda não está visível no servidor. Mantenha o app aberto e tente novamente.';

  @override
  String get devicesFailureDeviceUnavailable => 'O dispositivo desktop ainda não está visível no servidor. Mantenha o app aberto, atualize o QR e tente novamente.';

  @override
  String get devicesFailureCompanionRequired => 'O acesso companion para desktop não está ativado para este perfil. Ative no telefone principal e tente novamente.';

  @override
  String get devicesFailureCompanionLimit => 'O limite de dispositivos desktop já está em uso para este perfil. Remova um desktop antigo ou aumente os lugares disponíveis.';

  @override
  String get devicesFailurePrimaryRequired => 'Crie a conta principal no telefone primeiro e depois vincule o desktop com QR.';

  @override
  String get devicesFailureInvalidQr => 'Este QR não é um código de autorização de dispositivo.';

  @override
  String get devicesFailureQrExpired => 'O código QR expirou. Gere um novo no desktop.';

  @override
  String get devicesFailureServerMismatch => 'Este QR pertence a outro servidor. Coloque telefone e desktop no mesmo servidor e tente novamente.';

  @override
  String get devicesFailureProfileMismatch => 'O pacote de sincronização aponta para outro perfil. Gere um novo QR e tente novamente.';

  @override
  String get devicesFailureRequestNotFound => 'A solicitação de sincronização do desktop não foi encontrada ou já expirou. Gere um novo QR.';

  @override
  String get devicesFailureSessionExpired => 'A sessão QR expirou. Gere um novo QR e tente novamente.';

  @override
  String get devicesFailureSessionValidation => 'A validação da sessão QR falhou. Gere um novo QR e tente novamente.';

  @override
  String get devicesFailureStateMismatch => 'O estado da solicitação de sincronização não corresponde mais. Gere um novo QR e tente novamente.';

  @override
  String get devicesFailureDeviceMismatch => 'O pacote de sincronização aponta para outro dispositivo. Gere um novo QR e tente novamente.';

  @override
  String get devicesFailureDeclined => 'A entrada foi recusada no telefone principal. Gere um novo QR para tentar novamente.';

  @override
  String get devicesFailureInvalidPayload => 'Pacote de sincronização do desktop inválido. Gere um novo QR e tente novamente.';

  @override
  String get devicesFailureInterrupted => 'A sincronização segura foi interrompida antes de terminar. Gere um novo QR e tente novamente.';

  @override
  String get devicesNewUser => 'Novo usuário';

  @override
  String get devicesNewUserDesktopConfirm => 'Limpar dados locais e preparar este dispositivo desktop para entrada por QR a partir do telefone principal?';

  @override
  String get devicesNewUserMobileConfirm => 'Limpar o perfil local atual e registrar um novo usuário neste dispositivo?';

  @override
  String get devicesCreateAction => 'Criar';

  @override
  String get devicesScanDeviceQr => 'Escanear QR do dispositivo';

  @override
  String get devicesRequestApproved => 'Solicitação aprovada. Pacote de sincronização enviado ao desktop.';

  @override
  String get devicesRequestDeclined => 'Solicitação recusada. O desktop continuará não autenticado.';

  @override
  String get devicesApproveSignInTitle => 'Aprovar entrada neste dispositivo?';

  @override
  String get devicesConfirmSyncPrimary => 'Confirme a sincronização a partir do dispositivo principal (telefone).';

  @override
  String devicesApprovalDeviceOnly(String name) {
    return 'Dispositivo: $name. A aprovação só é permitida a partir do telefone principal.';
  }

  @override
  String get devicesSyncChats => 'Sincronizar conversas';

  @override
  String get devicesSyncSettings => 'Sincronizar configurações';

  @override
  String get devicesSyncMedia => 'Sincronizar mídia';

  @override
  String get devicesDeclineSignIn => 'Recusar entrada';

  @override
  String get devicesApprove => 'Aprovar';

  @override
  String get devicesTitle => 'Dispositivos';

  @override
  String get devicesConnectDevice => 'Conectar dispositivo';

  @override
  String get devicesPrimaryDeviceTitle => 'Este é o dispositivo principal';

  @override
  String get devicesPrimaryDeviceSubtitle => 'A permissão para sincronizar conversas, configurações e mídia é concedida apenas aqui.';

  @override
  String get devicesQrSessionExpiredNewCode => 'A sessão QR expirou. Gere um novo código.';

  @override
  String devicesQrExpiresIn(String time) {
    return 'QR expira em $time';
  }

  @override
  String get devicesWaitingQrScan => 'Aguardando leitura do QR no telefone.';

  @override
  String get devicesQrScannedConfirm => 'QR lido. Confirme a entrada no telefone.';

  @override
  String get devicesApplyingSecureBundle => 'Aplicando pacote de sincronização segura…';

  @override
  String get devicesAuthorizationFailed => 'Falha na autorização. Tente novamente.';

  @override
  String get devicesUnauthenticatedChooseAction => 'Você não está autenticado. Escolha uma ação abaixo.';

  @override
  String get devicesAuthenticated => 'Dispositivo autenticado.';

  @override
  String get devicesDesktopWebAuthorization => 'Autorização Desktop/Web';

  @override
  String get devicesDesktopModeDescription => 'Escolha o modo: registrar um novo usuário ou entrar por QR com aprovação no telefone.';

  @override
  String get devicesCancelQr => 'Cancelar QR';

  @override
  String get devicesRefreshQr => 'Atualizar QR';

  @override
  String get devicesSignInViaQr => 'Entrar por QR';

  @override
  String get devicesOpenPrimaryInstruction => 'Abra o Secretly no telefone principal → Configurações → Dispositivos → Conectar dispositivo.';

  @override
  String get storageSection => 'Armazenamento';

  @override
  String get storageSectionSubtitle => 'Cache e downloads neste dispositivo';

  @override
  String get storageUsageTitle => 'Uso do armazenamento';

  @override
  String get storageCategoryMedia => 'Cache de mídia';

  @override
  String get storageCategoryVoiceTranscripts => 'Transcrições de voz';

  @override
  String get storageCategoryVoiceModel => 'Modelo de voz off-line';

  @override
  String get storageCategoryStickers => 'Figurinhas';

  @override
  String get storageCategoryEmoji => 'Emojis animados';

  @override
  String get storageCategoryProfileMedia => 'Minha galeria e avatares';

  @override
  String get storageCategoryRecents => 'Arquivos recentes';

  @override
  String get storageTotal => 'Total';

  @override
  String get storageCalculating => 'Calculando…';

  @override
  String get storageClearCache => 'Limpar cache';

  @override
  String get storageClearCacheHint => 'Remove mídia em cache, avatares de contatos e emojis animados. Sua galeria, figurinhas e conversas são mantidas; a mídia é baixada novamente ao visualizar.';

  @override
  String get storageClearing => 'Limpando cache…';

  @override
  String get storageClearedToast => 'Cache limpo';

  @override
  String get storageRemoveVoiceModel => 'Remover modelo de voz off-line (140 MB)';

  @override
  String get storageRemoveVoiceModelHint => 'Libera o modelo de reconhecimento de voz no dispositivo. Ele é baixado novamente automaticamente na próxima vez que você transcrever uma mensagem de voz.';

  @override
  String get storageRemoveVoiceModelConfirmTitle => 'Remover modelo de voz?';

  @override
  String get storageRemoveVoiceModelConfirmBody => 'O modelo de reconhecimento de voz de 140 MB será excluído do dispositivo. Ele é baixado novamente automaticamente na próxima vez que você transcrever uma mensagem de voz.';

  @override
  String get storageRemoveVoiceModelConfirm => 'Remover';

  @override
  String get storageVoiceModelNotInstalled => 'Nenhum modelo de voz está instalado';

  @override
  String get storageVoiceModelRemovedToast => 'Modelo de voz removido';

  @override
  String get backupStateProtected => 'Seu histórico está protegido';

  @override
  String get backupStateUnprotected => 'Seu histórico não está protegido';

  @override
  String get backupStateFailing => 'Os backups estão falhando';

  @override
  String get backupStateStale => 'O backup está desatualizado';

  @override
  String get backupStateNone => 'Ainda sem backup';

  @override
  String backupLastAt(Object time) {
    return 'Último backup: $time';
  }

  @override
  String get backupIntroHint => 'Um backup permite levar suas conversas para um novo aparelho';

  @override
  String get backupAccessUpgradeTitle => 'Salve a cópia novamente';

  @override
  String get backupAccessUpgradeBody => 'Sua cópia no servidor foi criada no formato antigo: ela pode ser baixada por quem souber o identificador do perfil. O conteúdo continua criptografado com sua senha, mas uma segunda barreira não faz mal. Salvar de novo adiciona uma verificação de senha no próprio servidor.';

  @override
  String get backupAccessUpgradeAction => 'Salvar novamente';

  @override
  String get backupSectionAutomatic => 'Automático';

  @override
  String get backupAutoToggle => 'Fazer backup automaticamente';

  @override
  String get backupPassword => 'Senha';

  @override
  String get backupPasswordSet => 'Definida';

  @override
  String get backupPasswordNotSet => 'Não definida';

  @override
  String get backupPasswordSaved => 'Senha salva';

  @override
  String get backupWhere => 'Onde';

  @override
  String get backupHowOften => 'Com que frequência';

  @override
  String get backupIncludeMedia => 'Incluir mídia';

  @override
  String get backupAutoFooter => 'O backup é criptografado com sua senha. Sem ela nada pode ser restaurado — guarde-a em segurança. A mídia nunca é enviada ao servidor.';

  @override
  String get backupNow => 'Fazer backup agora';

  @override
  String get backupSectionRestore => 'Restaurar';

  @override
  String get backupRestoreAction => 'Restaurar de um backup';

  @override
  String get backupRestoreFooter => 'Substitui as conversas e configurações deste aparelho pelo conteúdo do backup.';

  @override
  String get backupSectionKey => 'Chave do Secretly ID';

  @override
  String get backupKeyShow => 'Mostrar a chave';

  @override
  String get backupKeyRestore => 'Restaurar com uma chave';

  @override
  String get backupKeyFooter => 'Restaura apenas seu Secretly ID — não contém conversas. Restaurar com uma chave apaga os dados locais.';

  @override
  String get backupDestServerDevice => 'Servidor e aparelho';

  @override
  String get backupDestServer => 'Servidor';

  @override
  String get backupDestDevice => 'Aparelho';

  @override
  String get backupDestNone => 'Não escolhido';

  @override
  String get backupDestServerOnly => 'Somente servidor';

  @override
  String get backupDestDeviceOnly => 'Somente aparelho';

  @override
  String get backupTileOff => 'Desligado — seu histórico não está protegido';

  @override
  String get backupTilePending => 'Ligado, mas ainda não foi executado';

  @override
  String get backupTileFailing => 'Não está funcionando — verifique';

  @override
  String get backupTileStale => 'Sem atualização há algum tempo';

  @override
  String get backupPasswordChange => 'Alterar senha';

  @override
  String get backupPasswordRemove => 'Remover senha';

  @override
  String get chatUndecryptablePending => 'Chegou uma mensagem, mas ainda não pode ser lida — restaurando a sessão segura…';

  @override
  String get liquidGlassTitle => 'Vidro líquido';

  @override
  String get liquidGlassSubtitle => 'Barras e ilhas com refração. Desligue para o material simples — gasta menos energia e esquenta menos.';

  @override
  String get billingPendingTitle => 'Aguardando o pagamento';

  @override
  String get billingPendingBody => 'O pedido foi criado, mas o pagamento ainda não foi confirmado. Conclua o pagamento pelo método escolhido — o Premium será ativado sozinho.';

  @override
  String get callsHideAddressTitle => 'Ocultar meu endereço nas chamadas';

  @override
  String get callsHideAddressSubtitle => 'Pelo nosso servidor: a outra pessoa não verá seu endereço IP, mas a latência pode aumentar';

  @override
  String get desktopJoinRoomByLink => 'Entrar por link';

  @override
  String get desktopJoinRoomLinkHint => 'Cole o link do convite';

  @override
  String get desktopJoinRoomLinkInvalid => 'Este não é um link de convite para uma sala';

  @override
  String get desktopRoomLimitTitle => 'Limite de salas atingido';

  @override
  String desktopRoomLimitCreate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Você pode criar no máximo $count salas.',
      one: 'Você pode criar no máximo $count sala.',
    );
    return '$_temp0';
  }

  @override
  String desktopRoomLimitJoin(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Você pode estar em no máximo $count salas. Para entrar em uma nova, saia primeiro de uma das suas salas.',
      one: 'Você pode estar em no máximo $count sala. Para entrar em uma nova, saia primeiro de uma das suas salas.',
    );
    return '$_temp0';
  }

  @override
  String get desktopRoomLimitPremium => 'Com o Premium, esse limite é maior — a assinatura é feita no app do celular.';

  @override
  String get desktopOfflineLockTitle => 'Pedir a senha após muito tempo sem conexão';

  @override
  String get desktopOfflineLockDescription => 'Se este computador não falar com o servidor por mais tempo que o limite, ele pede a senha ao iniciar. Um computador perdido nunca recebe a desconexão remota, mas alcança esse limite.';

  @override
  String get desktopOfflineLockNever => 'Nunca';

  @override
  String get desktopOfflineLockDays7 => '7 dias';

  @override
  String get desktopOfflineLockDays14 => '14 dias';

  @override
  String get desktopOfflineLockDays30 => '30 dias';

  @override
  String get desktopPollTitle => 'Enquete';

  @override
  String get desktopPollAnonymous => 'Enquete anônima';

  @override
  String get desktopPollClosed => 'Encerrada';

  @override
  String desktopPollVoters(Object count) {
    return 'Votaram: $count';
  }

  @override
  String get desktopPollMultipleHint => 'Você pode escolher várias';

  @override
  String get desktopPollCloseAction => 'Encerrar a enquete';

  @override
  String get desktopEventTitle => 'Evento';

  @override
  String get desktopEventGoing => 'Vou';

  @override
  String get desktopEventMaybe => 'Talvez';

  @override
  String get desktopEventNo => 'Não vou';

  @override
  String get desktopPollNewTitle => 'Nova enquete';

  @override
  String get desktopPollQuestionHint => 'Pergunta';

  @override
  String desktopPollOptionHint(Object index) {
    return 'Opção $index';
  }

  @override
  String get desktopPollAddOption => 'Adicionar opção';

  @override
  String get desktopPollCreateAction => 'Criar';

  @override
  String get desktopPollNeedTwo => 'É preciso uma pergunta e pelo menos duas opções';

  @override
  String get desktopPollMultipleLabel => 'Várias respostas';

  @override
  String get desktopPollAnonymousLabel => 'Anônima';

  @override
  String get desktopEventNewTitle => 'Novo evento';

  @override
  String get desktopEventTitleHint => 'Título';

  @override
  String get desktopEventDescriptionHint => 'Descrição';

  @override
  String get desktopEventLocationHint => 'Local';

  @override
  String get desktopEventPickWhen => 'Escolher data e hora';

  @override
  String get desktopEventNeedTitleAndDate => 'São necessários um título e uma data';

  @override
  String get desktopViewerOpenExternally => 'Abrir em outro app';

  @override
  String get desktopViewerSaveAs => 'Salvar como…';

  @override
  String desktopViewerPage(Object page, Object total) {
    return 'Página $page de $total';
  }

  @override
  String get desktopViewerFailed => 'Não foi possível mostrar o arquivo';

  @override
  String get desktopViewerPageFailed => 'Não foi possível mostrar esta página';

  @override
  String get desktopViewerTooLarge => 'O arquivo é grande demais para mostrar aqui';

  @override
  String get desktopSupportAttach => 'Anexar um arquivo';

  @override
  String desktopSupportAttachHint(Object limit) {
    return 'Uma captura de tela ou um arquivo de log — até $limit. O anexo é criptografado junto com a mensagem.';
  }

  @override
  String desktopSupportTooLarge(Object limit) {
    return 'O arquivo é maior que $limit e não pode ser enviado';
  }

  @override
  String get desktopSupportUnreadable => 'Não foi possível ler o arquivo';

  @override
  String get desktopSupportRemoveAttachment => 'Remover o anexo';

  @override
  String desktopSupportMegabytes(Object value) {
    return '$value MB';
  }

  @override
  String get desktopSupportYou => 'Você';

  @override
  String get desktopSupportShrunk => 'A imagem foi reduzida para caber';

  @override
  String get desktopStickerPackTitle => 'Pacote de figurinhas';

  @override
  String get desktopStickerPackAddPlain => 'Adicionar o pacote';

  @override
  String get desktopStickerPackInstalled => 'Instalado';

  @override
  String get desktopStickerPackInstalling => 'Instalando…';

  @override
  String get desktopStickerPackOwn => 'Este é o seu próprio pacote';

  @override
  String get desktopStickerPackNoAuthor => 'O autor do pacote é desconhecido — abra a mesma figurinha em uma conversa individual';

  @override
  String desktopStickerPackInstallingProgress(Object done, Object total) {
    return 'Instalando… $done/$total';
  }

  @override
  String desktopStickerPackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count figurinhas',
      one: '$count figurinha',
    );
    return '$_temp0';
  }

  @override
  String desktopStickerPackAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adicionar $count figurinhas',
      one: 'Adicionar $count figurinha',
    );
    return '$_temp0';
  }

  @override
  String get desktopPairingTitle => 'Conecte o Secretly Desktop';

  @override
  String desktopPairingHowTo(String settings, String devices, String button) {
    return 'No celular abra Secretly → $settings → $devices → “$button” e escaneie este QR code.';
  }

  @override
  String get desktopPairingPreparingQr => 'Preparando o QR…';

  @override
  String get desktopPairingQrUnavailable => 'QR indisponível';

  @override
  String get desktopPairingCodeExpired => 'O código expirou — atualizando…';

  @override
  String desktopPairingCodeValidFor(Object time) {
    return 'O código é válido por mais $time';
  }

  @override
  String get desktopPairingPrepareFailed => 'Não foi possível preparar o código. Verifique sua conexão com a internet e tente novamente.';

  @override
  String get desktopPairingRevoked => 'Este dispositivo foi removido da conta, por isso nenhum código é criado.\nConecte o computador novamente — ele receberá uma nova identidade de dispositivo, e a antiga continua revogada. Só uma confirmação pelo celular dá acesso às conversas.';

  @override
  String get desktopPairingPreparingNew => 'Preparando uma nova conexão…';

  @override
  String get desktopPairingConnectAsNew => 'Conectar como novo dispositivo';

  @override
  String get desktopPairingIdentityResetFailed => 'Não foi possível recriar a identidade do dispositivo. Reinicie o aplicativo e tente novamente.';

  @override
  String get desktopPairingWaitingConfirm => 'Aguardando confirmação…';

  @override
  String get desktopPairingNewQr => 'Gerar um novo QR';

  @override
  String get desktopPairingCreatingRequest => 'Criando a solicitação…';

  @override
  String get desktopPairingReadyToScan => 'Pronto para escanear';

  @override
  String get desktopPairingWaitingScan => 'Aguardando a leitura no celular…';

  @override
  String get desktopPairingScannedConfirmOnPhone => 'QR escaneado — confirme no celular.';

  @override
  String get desktopPairingFetchingProfile => 'Obtendo o perfil e as chaves…';

  @override
  String get desktopPairingConnectedLoading => 'Conectado. Carregando…';

  @override
  String get desktopPairingConnectionError => 'Erro de conexão. Tente novamente.';

  @override
  String get desktopMenuReaction => 'Reação';

  @override
  String get desktopMenuContinueInTopic => 'Continuar em um tópico';

  @override
  String get desktopMenuCopySelection => 'Copiar a seleção';

  @override
  String get desktopMenuCopyText => 'Copiar o texto';

  @override
  String get desktopMenuCopyLink => 'Copiar o link';

  @override
  String get desktopMenuTranslate => 'Traduzir';

  @override
  String get desktopMenuHideTranslation => 'Ocultar a tradução';

  @override
  String get desktopMenuSelect => 'Selecionar';

  @override
  String get desktopMenuPhotoOrVideo => 'Foto ou vídeo';

  @override
  String get desktopMenuContact => 'Contato';

  @override
  String get desktopMenuLocation => 'Localização';

  @override
  String get desktopListPinned => 'FIXADOS';

  @override
  String get desktopListToday => 'HOJE';

  @override
  String get desktopListYesterday => 'ONTEM';

  @override
  String get desktopListThisWeek => 'ESTA SEMANA';

  @override
  String get desktopListEarlier => 'ANTES';

  @override
  String get desktopListNothingFound => 'Nada encontrado';

  @override
  String get desktopListAddFavourite => 'Adicionar aos favoritos';

  @override
  String get desktopListRemoveFavourite => 'Remover dos favoritos';

  @override
  String get desktopListMute => 'Silenciar';

  @override
  String get desktopListMarkRead => 'Marcar como lida';

  @override
  String get desktopListArchive => 'Arquivar';

  @override
  String get desktopListFolders => 'Pastas';

  @override
  String get desktopListCreate => 'Criar';

  @override
  String get desktopListTyping => 'digitando';

  @override
  String get desktopListDraftPrefix => 'Rascunho: ';

  @override
  String desktopListDiscussion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Conversa · $count participantes',
      one: 'Conversa · $count participante',
    );
    return '$_temp0';
  }

  @override
  String get desktopCallServerSilent => 'O servidor não respondeu. Tente novamente ou saia da chamada.';

  @override
  String get desktopCallRoomMissing => 'A sala não está disponível no servidor — não é possível iniciar uma chamada nela.';

  @override
  String get desktopCallNoServer => 'Sem conexão com o servidor. Verifique sua conexão.';

  @override
  String get desktopCallJoinFailed => 'Não foi possível entrar na chamada. Verifique a conexão e tente novamente.';

  @override
  String desktopCallSharingScreen(Object name) {
    return '$name está compartilhando a tela';
  }

  @override
  String get desktopCallRoomEmpty => 'Ainda não foi escrito nada na sala';

  @override
  String get desktopCallMessageHint => 'Mensagem para a sala…';

  @override
  String get desktopCallSendToRoom => 'Enviar para a sala';

  @override
  String desktopCallParticipantsTab(Object count) {
    return 'Participantes · $count';
  }

  @override
  String get desktopCallNotesTab => 'Notas';

  @override
  String get desktopCallLinkCopied => 'Link copiado';

  @override
  String get desktopCallFailed => 'Não foi possível';

  @override
  String desktopCallFailedWith(Object error) {
    return 'Não foi possível: $error';
  }

  @override
  String get desktopCallMicOn => 'Ligar o microfone';

  @override
  String get desktopCallMicOff => 'Desligar o microfone';

  @override
  String get desktopCallCamOn => 'Ligar a câmera';

  @override
  String get desktopCallCamOff => 'Desligar a câmera';

  @override
  String get desktopCallNoMediaVideo => 'O servidor não forneceu canal de mídia — o vídeo está indisponível';

  @override
  String get desktopCallLayoutSingle => 'Um';

  @override
  String get desktopCallLayoutGrid => 'Grade';

  @override
  String get desktopCallShowOneLarge => 'Mostrar uma pessoa em tamanho grande';

  @override
  String get desktopCallShowGrid => 'Mostrar todos em grade';

  @override
  String get desktopCallScreen => 'Tela';

  @override
  String get desktopCallShareStop => 'Parar o compartilhamento da tela';

  @override
  String get desktopCallShareStart => 'Compartilhar a tela';

  @override
  String get desktopCallNoMediaScreen => 'O servidor não forneceu canal de mídia — o compartilhamento de tela está indisponível';

  @override
  String get desktopCallLeave => 'Sair';

  @override
  String get desktopCallLeaveCall => 'Sair da chamada';

  @override
  String get desktopCallNoMediaBoth => 'O servidor não forneceu canal de mídia: esta chamada não terá som nem vídeo';

  @override
  String get desktopCallDiscussion => 'Conversa';

  @override
  String desktopCallDiscussionOf(Object title) {
    return 'Conversa · $title';
  }

  @override
  String get desktopCallEncrypted => 'A chamada é criptografada de ponta a ponta';

  @override
  String get desktopRoomCallTransportEncrypted => 'Criptografada em trânsito até nosso servidor de mídia — ainda não de ponta a ponta';

  @override
  String desktopCallDurationOnAir(Object duration, Object count) {
    return '$duration · $count no ar';
  }

  @override
  String get desktopCallExitFullScreen => 'Sair da tela cheia';

  @override
  String get desktopCallFullScreen => 'Tela cheia';

  @override
  String get desktopCallDemoRoom => 'Sala de demonstração';

  @override
  String get desktopCallNoCallYet => 'Ainda não há chamada';

  @override
  String get desktopCallDemoExplain => 'Existe apenas neste computador e não está no servidor — não é possível iniciar uma chamada. Em uma sala real o botão funciona.';

  @override
  String get desktopCallStartHint => 'Comece — os outros verão o convite na sala';

  @override
  String get desktopCallVoiceOnly => 'Só voz';

  @override
  String get desktopCallWithCamera => 'Com câmera';

  @override
  String get desktopCallConnecting => 'Conectando…';

  @override
  String get desktopCallOngoing => 'Há uma conversa em andamento';

  @override
  String desktopCallOnAir(Object count) {
    return '$count no ar';
  }

  @override
  String get desktopCallJoin => 'Entrar';

  @override
  String get desktopCallFullScreenShort => 'Tela cheia';

  @override
  String get desktopCallReconnecting => 'reconectando';

  @override
  String get desktopCallCannotHear => 'não ouve';

  @override
  String get desktopCallSharingShort => 'está compartilhando a tela';

  @override
  String get desktopCallCameraOn => 'câmera ligada';

  @override
  String get desktopCallPickDevice => 'Escolher um dispositivo';

  @override
  String get desktopCallPreparingLink => 'Preparando o link…';

  @override
  String get desktopCallInvite => 'Convidar';

  @override
  String desktopCallFps(Object fps) {
    return '$fps q/s';
  }

  @override
  String get desktopSettingsTitle => 'Configurações';

  @override
  String get desktopSettingsGroupApp => 'Aplicativo';

  @override
  String get desktopSettingsGroupPrivacy => 'Privacidade e segurança';

  @override
  String get desktopSettingsGroupAccount => 'Conta e dados';

  @override
  String get desktopSettingsGeneralLabel => 'Geral';

  @override
  String get desktopSettingsGeneralSubtitle => 'Idioma, comportamento do aplicativo';

  @override
  String get desktopSettingsGeneralKeywords => 'idioma, região, enter, envio, entrada';

  @override
  String get desktopSettingsAppearanceLabel => 'Aparência';

  @override
  String get desktopSettingsAppearanceSubtitle => 'Tema, acento, papel de parede da conversa';

  @override
  String get desktopSettingsAppearanceKeywords => 'tema, acento, fundo, balões, cor, escuro, marcas, animação';

  @override
  String get desktopSettingsShortcutsLabel => 'Atalhos de teclado';

  @override
  String get desktopSettingsShortcutsSubtitle => 'O que apertar para ser mais rápido';

  @override
  String get desktopSettingsShortcutsKeywords => 'teclas, atalhos, rápido, cmd, ctrl';

  @override
  String get desktopSettingsPowerLabel => 'Consumo de energia';

  @override
  String get desktopSettingsPowerSubtitle => 'O que gasta a bateria';

  @override
  String get desktopSettingsPowerKeywords => 'bateria, animação, molduras, vidro, desempenho, calor';

  @override
  String get desktopSettingsNotificationsLabel => 'Notificações';

  @override
  String get desktopSettingsNotificationsSubtitle => 'Sons, prévia, silêncio';

  @override
  String get desktopSettingsNotificationsKeywords => 'som, prévia, silêncio, não perturbe, faixa, texto';

  @override
  String get desktopSettingsCallsLabel => 'Chamadas';

  @override
  String get desktopSettingsCallsSubtitle => 'Receber chamadas e compartilhar a tela';

  @override
  String get desktopSettingsCallsKeywords => 'chamadas, recebidas, compartilhamento de tela, vídeo, áudio';

  @override
  String get desktopSettingsMediaLabel => 'Som e vídeo';

  @override
  String get desktopSettingsMediaSubtitle => 'Câmera e microfone para chamadas';

  @override
  String get desktopSettingsMediaKeywords => 'câmera, microfone, dispositivo, webcam, fones, som, vídeo';

  @override
  String get desktopSettingsPrivacyLabel => 'Privacidade';

  @override
  String get desktopSettingsPrivacySubtitle => 'Quem vê o que sobre você';

  @override
  String get desktopSettingsPrivacyKeywords => 'quem vê, visto por último, foto, chamadas, mensagens, encaminhar, apelido, busca, desconhecidos';

  @override
  String get desktopSettingsSecurityLabel => 'Segurança';

  @override
  String get desktopSettingsSecuritySubtitle => 'Criptografia e dispositivos verificados';

  @override
  String get desktopSettingsSecurityKeywords => 'criptografia, e2ee, verificados, bloqueio, senha, touch id, verificação';

  @override
  String get desktopSettingsBackupLabel => 'Backup';

  @override
  String get desktopSettingsBackupSubtitle => 'O que salva o histórico das conversas';

  @override
  String get desktopSettingsBackupKeywords => 'backup, cópia, restauração, safe backup, senha, mídia';

  @override
  String get desktopSettingsBlockedLabel => 'Bloqueados';

  @override
  String get desktopSettingsBlockedSubtitle => 'Quem não tem acesso a você';

  @override
  String get desktopSettingsBlockedKeywords => 'bloqueio, bloqueados, desbloquear, lista negra, spam';

  @override
  String get desktopSettingsDevicesLabel => 'Sessões e dispositivos';

  @override
  String get desktopSettingsDevicesSubtitle => 'Sessões ativas';

  @override
  String get desktopSettingsDevicesKeywords => 'dispositivos, sessões, qr, vínculo, sair, backup';

  @override
  String get desktopSettingsAccountLabel => 'Conta';

  @override
  String get desktopSettingsAccountSubtitle => 'Perfil e saída';

  @override
  String get desktopSettingsAccountKeywords => 'nome, sobre mim, id, sair, redefinir';

  @override
  String get desktopSettingsStorageLabel => 'Armazenamento';

  @override
  String get desktopSettingsStorageSubtitle => 'Cache, downloads';

  @override
  String get desktopSettingsStorageKeywords => 'cache, espaço, limpar, mídia, downloads';

  @override
  String get desktopSettingsSupportLabel => 'Suporte';

  @override
  String get desktopSettingsSupportSubtitle => 'Uma conversa criptografada conosco';

  @override
  String get desktopSettingsSupportKeywords => 'suporte, ajuda, problema, erro, escrever';

  @override
  String get desktopSettingsAboutLabel => 'Sobre';

  @override
  String get desktopSettingsAboutKeywords => 'versão, compilação, licenças, site';

  @override
  String get desktopSettingsDangerLabel => 'Excluir a conta';

  @override
  String get desktopSettingsEndCallFirst => 'Encerre primeiro a chamada ativa.';

  @override
  String get desktopSettingsSignOutTitle => 'Sair da conta neste computador?';

  @override
  String get desktopSettingsSignOutBody => 'Deste computador serão removidas as conversas, as chaves e o cache. A conta e o histórico no celular não são afetados — o computador pode ser conectado de novo por QR code.';

  @override
  String get desktopSettingsSignOut => 'Sair';

  @override
  String desktopSettingsSignOutFailed(Object error) {
    return 'Não foi possível sair: $error';
  }

  @override
  String get desktopSettingsActive => 'ativo';

  @override
  String get desktopGeneralSystemLanguage => 'Do sistema';

  @override
  String get desktopGeneralInterfaceLanguage => 'Idioma da interface';

  @override
  String get desktopGeneralAppliesAtOnce => 'Aplica-se imediatamente';

  @override
  String get desktopGeneralBehaviour => 'Comportamento';

  @override
  String get desktopGeneralEnterSends => 'Enter envia a mensagem';

  @override
  String get desktopGeneralShiftEnterNewline => 'Shift+Enter inicia uma nova linha';

  @override
  String get desktopGeneralEnterNewline => 'Enter inicia uma nova linha, Shift+Enter envia';

  @override
  String get desktopGeneralHoverMenu => 'Menu ao passar sobre uma mensagem';

  @override
  String get desktopGeneralHoverMenuOn => 'Acima da mensagem aparecem reações e ações';

  @override
  String get desktopGeneralHoverMenuOff => 'As ações estão no botão direito';

  @override
  String get desktopGeneralLinkPreviews => 'Prévia de links';

  @override
  String get desktopGeneralLinkPreviewsOn => 'O cartão do link segue com a mensagem';

  @override
  String get desktopGeneralLinkPreviewsOff => 'Os links seguem sem cartão e nenhuma página é aberta';

  @override
  String get desktopGeneralDoubleClickReply => 'Clique duplo para responder';

  @override
  String get desktopGeneralDoubleClickReplyHint => 'Clique duplo em uma mensagem para respondê-la. No texto, seleciona uma palavra';

  @override
  String get desktopPowerAnimations => 'Animações';

  @override
  String get desktopPowerAnimationsHint => 'Tudo está ligado por padrão. Desligue de cima para baixo se o notebook esquentar ou a bateria cair.';

  @override
  String get desktopPowerFramesTitle => 'Animação de molduras e status';

  @override
  String get desktopPowerFramesHint => 'Molduras de avatar animadas e status com emoji dos outros. A mais pesada das três — desligue primeiro.';

  @override
  String get desktopPowerGlassBubbles => 'Balões de vidro';

  @override
  String get desktopPowerGlassBubblesHint => 'Desfoque atrás das mensagens recebidas';

  @override
  String get desktopPowerMattePanels => 'Painéis foscos';

  @override
  String get desktopPowerMattePanelsHint => 'Desfoque em painéis e janelas pop-up';

  @override
  String get desktopPowerNotAffectedTitle => 'O que isto não afeta';

  @override
  String get desktopPowerNotAffectedHint => 'A entrega de mensagens, a criptografia e as notificações funcionam igual com qualquer valor. Estas opções afetam apenas o desenho.';

  @override
  String get desktopNotifHidden => 'Oculto';

  @override
  String get desktopNotifSenderOnly => 'Apenas o remetente';

  @override
  String get desktopNotifSenderAndText => 'Remetente e texto';

  @override
  String get desktopNotifUnavailableHere => 'Não disponível nesta plataforma.';

  @override
  String get desktopNotifShowPreview => 'Mostrar uma prévia da mensagem';

  @override
  String get desktopNotifInSystem => 'Em notificações e janelas pop-up';

  @override
  String get desktopNotifDirectChats => 'Conversas individuais';

  @override
  String get desktopNotifDirectChatsHint => 'Avisos de mensagens individuais';

  @override
  String get desktopNotifRooms => 'Salas';

  @override
  String get desktopNotifRoomsHint => 'Avisos de mensagens nas salas';

  @override
  String get desktopNotifSound => 'Som';

  @override
  String get desktopNotifWhileFocused => 'Com a janela aberta';

  @override
  String get desktopNotifWhileFocusedHint => 'Notificar também mensagens de outras conversas. Nunca da conversa aberta';

  @override
  String get desktopNotifOwnWindows => 'Notificações como no Telegram';

  @override
  String get desktopNotifOwnWindowsHint => 'Janelinhas próprias no canto da tela: não roubam o foco e esperam enquanto o mouse está em cima. Desligado — notificações do sistema Windows.';

  @override
  String get desktopNotifDnd => 'Não perturbe';

  @override
  String get desktopNotifDndHint => 'Desligar todas as notificações';

  @override
  String get desktopWallpaperNavy => 'Azul-noite';

  @override
  String get desktopWallpaperGraphite => 'Grafite';

  @override
  String get desktopWallpaperTeal => 'Turquesa';

  @override
  String get desktopWallpaperPlum => 'Ameixa';

  @override
  String get desktopWallpaperWine => 'Vinho';

  @override
  String get desktopWallpaperMint => 'Menta';

  @override
  String get desktopWallpaperLavender => 'Lavanda';

  @override
  String get desktopWallpaperSunset => 'Pôr do sol';

  @override
  String get desktopWallpaperPeach => 'Pêssego';

  @override
  String get desktopWallpaperSky => 'Céu';

  @override
  String get desktopWallpaperMidnight => 'Meia-noite';

  @override
  String get desktopAppearanceHint => 'O esquema desta janela. O celular tem o seu — esta configuração não viaja para lugar nenhum.';

  @override
  String get desktopAppearanceScheme => 'Esquema';

  @override
  String get desktopAppearanceDark => 'Escuro';

  @override
  String get desktopAppearanceLight => 'Claro';

  @override
  String get desktopAppearanceAccent => 'Acento da interface';

  @override
  String get desktopAppearanceAccentHint => 'Botões, seus balões e as seleções em todo o aplicativo.';

  @override
  String get desktopAppearanceWallpaper => 'Papel de parede da conversa';

  @override
  String get desktopAppearanceWallPulse => 'O fundo acompanha a mensagem';

  @override
  String get desktopAppearanceWallPulseHint => 'Uma onda de luz percorre o padrão: para cima ao enviar, para baixo ao receber.';

  @override
  String get desktopAppearanceBubbleStyle => 'Estilo dos balões';

  @override
  String get desktopAppearanceBubbleStyleHint => 'A cor das suas mensagens enviadas em todas as conversas.';

  @override
  String get desktopAppearanceSenderColour => 'Cor do nome do remetente';

  @override
  String get desktopAppearanceSenderColourHint => 'A cor do apelido da outra pessoa nas conversas em grupo.';

  @override
  String get desktopAppearanceIndicatorColour => 'Cor dos indicadores';

  @override
  String get desktopAppearanceTabTheme => 'Tema e texto';

  @override
  String get desktopAppearanceTabWallpaper => 'Fundo da conversa';

  @override
  String get desktopAppearanceTabMessages => 'Mensagens';

  @override
  String get desktopAppearanceReset => 'Padrão';

  @override
  String get desktopAppearanceResetDone => 'A aparência voltou ao padrão';

  @override
  String get desktopAppearanceResetUndo => 'Desfazer';

  @override
  String get desktopAppearanceAutosave => 'Salvo automaticamente';

  @override
  String get desktopAppearancePremiumOnly => 'Isto é do Premium — a assinatura é feita no app do celular';

  @override
  String get desktopAppearancePresets => 'Conjuntos prontos';

  @override
  String get desktopAppearancePresetsHint => 'Acento, papel de parede, balões e indicadores com um clique';

  @override
  String get desktopAppearancePresetClassic => 'Clássico';

  @override
  String get desktopAppearancePresetOcean => 'Oceano';

  @override
  String get desktopAppearancePresetSunset => 'Pôr do sol';

  @override
  String get desktopAppearancePresetForest => 'Floresta';

  @override
  String get desktopAppearancePresetNight => 'Noite';

  @override
  String get desktopAppearanceSystem => 'Sistema';

  @override
  String get desktopAppearanceDensity => 'Densidade das mensagens';

  @override
  String get desktopAppearanceDensityCozy => 'Confortável';

  @override
  String get desktopAppearanceDensityCompact => 'Compacta';

  @override
  String get desktopAppearanceWallpaperAllChats => 'Papel de parede de todas as conversas. Os animados brilham suavemente';

  @override
  String get desktopAppearanceStatic => 'Estáticos';

  @override
  String get desktopAppearanceLive => 'Animados';

  @override
  String get desktopAppearanceLiveBadge => 'LIVE';

  @override
  String get desktopAppearanceDim => 'Escurecer';

  @override
  String get desktopAppearanceAnimPattern => 'Animação do padrão';

  @override
  String get desktopAppearanceLiveOnlyBadge => 'só papéis de parede animados';

  @override
  String get desktopWallAnimShortContinuous => 'Sempre';

  @override
  String get desktopWallAnimShortOnEnter => 'Ao abrir';

  @override
  String get desktopWallAnimShortTap => 'Ao clicar';

  @override
  String get desktopWallAnimShortOff => 'Desligada';

  @override
  String desktopAppearanceGoLive(Object link) {
    return 'Escolha $link para configurar a animação.';
  }

  @override
  String get desktopAppearanceGoLiveLink => 'papéis de parede animados';

  @override
  String get desktopAppearanceShape => 'Formato';

  @override
  String get desktopAppearanceShapeSharp => 'Retas';

  @override
  String get desktopAppearanceShapeMedium => 'Médias';

  @override
  String get desktopAppearanceShapeRound => 'Redondas';

  @override
  String get desktopAppearanceNamesMulti => 'Multicoloridos';

  @override
  String get desktopAppearanceIndicatorHint => 'Confirmações de leitura na lista de conversas, links e seleção de texto';

  @override
  String get desktopAppearanceSummaryPrefix => 'Agora:';

  @override
  String get desktopAppearanceSummaryDark => 'esquema escuro';

  @override
  String get desktopAppearanceSummaryLight => 'esquema claro';

  @override
  String get desktopAppearanceSummarySystem => 'esquema do sistema';

  @override
  String desktopAppearanceSummaryBubbles(Object name) {
    return 'balões “$name”';
  }

  @override
  String desktopAppearanceSummaryText(Object size) {
    return 'texto $size';
  }

  @override
  String get desktopAppearancePreview => 'Pré-visualização';

  @override
  String get desktopAppearancePreviewReplay => 'Reabrir';

  @override
  String get desktopAppearancePreviewReplayHint => 'Reabrir a conversa para ver a animação';

  @override
  String get desktopAppearancePreviewIncoming => 'Recebida';

  @override
  String get desktopAppearancePreviewIncomingHint => 'Receber uma mensagem';

  @override
  String get desktopAppearancePreviewChat => 'Equipe de design';

  @override
  String get desktopAppearancePreviewMembers => '5 membros, 3 online';

  @override
  String desktopAppearancePreviewTyping(Object name) {
    return '$name está digitando…';
  }

  @override
  String get desktopAppearancePreviewAnna => 'Ana';

  @override
  String get desktopAppearancePreviewMax => 'Max';

  @override
  String get desktopAppearancePreviewLiza => 'Lisa';

  @override
  String get desktopAppearancePreviewMsg1 => 'Mudei o papel de parede da nossa conversa — deem uma olhada';

  @override
  String get desktopAppearancePreviewMsg2 => 'Os animados são ótimos. Principalmente a onda quando você escreve';

  @override
  String get desktopAppearancePreviewMsg3 => 'Vou testar os mesmos';

  @override
  String get desktopAppearancePreviewMsg4 => 'Dá para mudar o tamanho do texto também?';

  @override
  String get desktopAppearancePreviewMsg5 => 'Sim, em “Aparência”. Mais em www.secretlyapp.com';

  @override
  String get desktopAppearancePreviewOwnDefault => 'Testando como ficam as novas configurações';

  @override
  String get desktopAppearancePreviewReply1 => 'Ficou ótimo!';

  @override
  String get desktopAppearancePreviewReply2 => 'Nossa, assim ficou bem melhor';

  @override
  String get desktopAppearancePreviewReply3 => 'Depois me conta qual papel de parede você escolheu';

  @override
  String get desktopAppearancePreviewReply4 => 'Essa cor de balões combina com você';

  @override
  String get desktopAppearancePreviewReply5 => 'Vou colocar os mesmos';

  @override
  String get desktopBackupEvery6h => 'A cada 6 horas';

  @override
  String get desktopBackupEvery12h => 'A cada 12 horas';

  @override
  String get desktopBackupDaily => 'Uma vez por dia';

  @override
  String get desktopBackupWeekly => 'Uma vez por semana';

  @override
  String get desktopBackupOffWarning => 'O backup automático está desligado — não haverá nada para restaurar o histórico';

  @override
  String get desktopBackupNeverRan => 'Ligado, mas ainda nunca foi executado';

  @override
  String desktopBackupLastFailedWith(Object error) {
    return 'O último backup falhou: $error';
  }

  @override
  String get desktopBackupLastFailed => 'O último backup falhou';

  @override
  String get desktopBackupStale => 'O backup não é atualizado há um tempo';

  @override
  String get desktopBackupFresh => 'O backup está atualizado';

  @override
  String get desktopBackupState => 'Estado';

  @override
  String get desktopBackupAutomatic => 'Backup automático';

  @override
  String get desktopBackupAutomaticHint => 'O backup é criptografado com a sua senha. Sem ela, nem nós nem ninguém consegue restaurá-lo — por isso é preciso lembrá-la.';

  @override
  String get desktopBackupCreateAuto => 'Criar automaticamente';

  @override
  String get desktopBackupUploadServer => 'Enviar para o servidor';

  @override
  String get desktopBackupUploadServerHint => 'Disponível de qualquer dispositivo';

  @override
  String get desktopBackupKeepLocal => 'Salvar neste computador';

  @override
  String get desktopBackupKeepLocalHint => 'Não depende da rede';

  @override
  String get desktopBackupIncludeMedia => 'Incluir a mídia';

  @override
  String get desktopBackupIncludeMediaHint => 'O backup ficará bem maior';

  @override
  String get desktopBackupFrequency => 'Frequência';

  @override
  String get desktopBackupNowhereTitle => 'O backup não é salvo em lugar nenhum';

  @override
  String get desktopBackupNowhereHint => 'O backup automático está ligado mas ambos os destinos estão desligados — ou seja, nenhum backup é criado. Ligue o servidor ou este computador.';

  @override
  String get desktopBackupRecoveryKey => 'Kit de recuperação';

  @override
  String get desktopBackupCreateRecoveryKey => 'Criar um kit de recuperação';

  @override
  String get desktopBackupRecoveryKeyHint => 'Você vai precisar dele se não restar nenhum dispositivo com o Secretly. Guarde-o separado da senha.';

  @override
  String desktopBackupKeyFailed(Object error) {
    return 'Não foi possível criar a chave: $error';
  }

  @override
  String get desktopBackupKeyPassword => 'Senha do kit de recuperação';

  @override
  String get desktopBackupPasswordsDiffer => 'As senhas não coincidem.';

  @override
  String get desktopBackupKeyPasswordHint => 'Esta senha criptografa o próprio kit. Não substitui a senha do aplicativo e não é armazenada em lugar nenhum — não pode ser recuperada.';

  @override
  String get desktopBackupPasswordAgain => 'De novo';

  @override
  String desktopUnblockTitle(Object name) {
    return 'Desbloquear $name?';
  }

  @override
  String get desktopUnblockBody => 'Esta pessoa poderá voltar a escrever e ligar para você.';

  @override
  String get desktopUnblockAction => 'Desbloquear';

  @override
  String get desktopPrivacyLastSeen => 'Visto por último';

  @override
  String get desktopPrivacyProfilePhoto => 'Fotos de perfil';

  @override
  String get desktopPrivacyForwarding => 'Encaminhamento de mensagens';

  @override
  String get desktopPrivacyCalls => 'Chamadas';

  @override
  String get desktopPrivacyVoice => 'Mensagens de voz';

  @override
  String get desktopPrivacyMessages => 'Mensagens';

  @override
  String get desktopPrivacyNobody => 'Ninguém';

  @override
  String get desktopPrivacyEverybody => 'Todos';

  @override
  String get desktopPrivacyContacts => 'Contatos';

  @override
  String get desktopPrivacyEncryption => 'Criptografia';

  @override
  String get desktopPrivacyEncryptionHint => 'Mensagens, arquivos e chamadas individuais são criptografados de ponta a ponta; as chaves ficam apenas nos seus dispositivos. A criptografia de ponta a ponta das chamadas em grupo está sendo ativada aos poucos: um cadeado na chamada indica que ela está ativa; sem ele, a chamada é criptografada apenas em trânsito.';

  @override
  String get desktopPrivacyE2eeActive => 'A criptografia de ponta a ponta está ativa';

  @override
  String get desktopPrivacyWhoSees => 'Quem vê';

  @override
  String get desktopPrivacyWhoSeesHint => 'As mesmas configurações de visibilidade do seu celular. “Contatos” é aplicado pelo aplicativo; o servidor só garante “Ninguém”.';

  @override
  String get desktopPrivacyVisibility => 'Visibilidade';

  @override
  String get desktopPrivacyByNickname => 'Visível pelo apelido';

  @override
  String get desktopPrivacyByNicknameHint => 'Permitir que encontrem você pelo apelido';

  @override
  String get desktopPrivacySuggest => 'Sugerir pessoas na busca';

  @override
  String get desktopPrivacyStrangers => 'Conversas novas de desconhecidos';

  @override
  String get desktopPrivacyStrangersHint => 'Para o arquivo e sem notificações';

  @override
  String get desktopPrivacyAutoDelete => 'Excluir minha conta';

  @override
  String get desktopPrivacyAutoDeleteHint => 'Se você não entrar por mais tempo que o prazo escolhido, a conta, as chaves, a cópia no servidor e as filas de mensagens são excluídas dos nossos servidores. A contagem reinicia a cada entrada.';

  @override
  String get desktopPrivacyIfAbsent => 'Se eu não entrar';

  @override
  String get desktopPrivacyIn1Month => 'Após 1 mês';

  @override
  String get desktopPrivacyIn3Months => 'Após 3 meses';

  @override
  String get desktopPrivacyIn6Months => 'Após 6 meses';

  @override
  String get desktopPrivacyIn1Year => 'Após um ano';

  @override
  String get desktopPrivacyIn2Years => 'Após 2 anos';

  @override
  String get desktopLockImmediately => 'Assim que o foco é perdido';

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
  String get desktopLockNoIdentityService => 'O serviço de verificação de identidade está indisponível — o bloqueio não foi ligado.';

  @override
  String get desktopLockNotConfirmed => 'O bloqueio não foi ligado: a confirmação não passou.';

  @override
  String get desktopLockTitle => 'Bloqueio do aplicativo';

  @override
  String get desktopLockTouchIdHint => 'Pedir Touch ID para voltar a entrar depois de perder o foco.';

  @override
  String get desktopLockPasswordHint => 'Pedir a senha do dispositivo para voltar a entrar depois de perder o foco.';

  @override
  String get desktopLockEnableTouchId => 'Ligar o Touch ID';

  @override
  String get desktopLockEnableLock => 'Ligar o bloqueio';

  @override
  String get desktopLockDevicePassword => 'Senha do dispositivo';

  @override
  String get desktopLockAfter => 'Bloquear após';

  @override
  String get desktopLockNow => 'Bloquear agora';

  @override
  String get desktopDevicesEndSessionTitle => 'Encerrar a sessão?';

  @override
  String desktopDevicesEndSessionBody(Object id) {
    return 'O dispositivo $id será desconectado do seu perfil. Para recuperar o acesso será preciso escanear o QR de novo. Continuar?';
  }

  @override
  String get desktopDevicesEnd => 'Encerrar';

  @override
  String desktopDevicesEndFailed(Object error) {
    return 'Não foi possível encerrar a sessão: $error';
  }

  @override
  String get desktopDevicesEnded => 'A sessão do dispositivo foi encerrada.';

  @override
  String get desktopDevicesActiveSessions => 'Sessões ativas';

  @override
  String get desktopDevicesDemoHint => 'Modo de demonstração · os dispositivos reais aparecem depois de conectar um perfil';

  @override
  String get desktopDevicesThisComputer => 'macOS · Este computador';

  @override
  String get desktopDevicesDemoMac => 'MacBook Pro · Ativo agora';

  @override
  String get desktopDevicesDemoIphone => 'iOS 18.2 · há 2 horas (demo)';

  @override
  String get desktopDevicesDemoIpad => 'iPadOS 18 · ontem (demo)';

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
  String get desktopDevicesHint => 'Os dispositivos vinculados a este perfil no servidor de chaves.';

  @override
  String get desktopDevicesLoadFailed => 'Não foi possível carregar';

  @override
  String get desktopDevicesRetry => 'Tentar de novo';

  @override
  String get desktopDevicesNone => 'Nenhum dispositivo encontrado';

  @override
  String get desktopDevicesNotLinked => 'O perfil ainda não está vinculado ao servidor.';

  @override
  String get desktopDevicesRefresh => 'Atualizar a lista';

  @override
  String get desktopAccentCustom => 'Cor própria';

  @override
  String get desktopPairTitle => 'Conectar um dispositivo';

  @override
  String get desktopPairHint => 'Mostre o QR code no dispositivo novo ou escaneie-o pelo celular';

  @override
  String get desktopPairRequestFailed => 'Não foi possível criar a solicitação de conexão';

  @override
  String get desktopPairCodeCopied => 'O conteúdo do QR foi copiado';

  @override
  String get desktopPairNewTitle => 'Conectar um novo dispositivo';

  @override
  String get desktopPairNewHint => 'No dispositivo novo abra o Secretly e escolha “Conectar por QR”. Depois escaneie o código abaixo.';

  @override
  String get desktopPairClose => 'Fechar';

  @override
  String get desktopPairCopyCode => 'Copiar o código';

  @override
  String get desktopPairRefreshQr => 'Atualizar o QR';

  @override
  String desktopSyncPulled(Object count) {
    return 'Novos eventos obtidos: $count';
  }

  @override
  String get desktopSyncTooOften => 'Solicitações demais — tente mais tarde';

  @override
  String get desktopSyncNothingNew => 'Concluído · não há eventos novos';

  @override
  String get desktopSyncDemoUnavailable => 'Não disponível no modo de demonstração';

  @override
  String desktopSyncBlobsPulled(Object blobs, Object convos) {
    return 'Anexos obtidos: $blobs (conversas: $convos)';
  }

  @override
  String desktopSyncNoBlobs(Object convos) {
    return 'Concluído · não há anexos novos (conversas: $convos)';
  }

  @override
  String get desktopSyncTitle => 'Histórico de outros dispositivos';

  @override
  String get desktopSyncHint => 'Pedir ao celular o histórico recente das conversas. Usado se o computador ficou offline mais de 7 dias ou acabou de ser conectado por QR.';

  @override
  String get desktopSyncRunning => 'Sincronizando…';

  @override
  String get desktopSyncAskHistory => 'Pedir o histórico';

  @override
  String get desktopSyncAsk => 'Pedir';

  @override
  String get desktopSyncBlobsRunning => 'Baixando anexos…';

  @override
  String get desktopSyncBlobsAction => 'Obter os anexos';

  @override
  String get desktopSyncBlobsHint => 'Baixa a mídia das conversas recentes quando os arquivos faltam localmente (após reconectar ou muito tempo offline).';

  @override
  String get desktopSyncBlobsShort => 'Obter';

  @override
  String desktopServerBackupOk(Object stamp, Object size, Object profile) {
    return 'Backup no servidor ✓ · $stamp · $size KB · perfil $profile';
  }

  @override
  String get desktopServerBackupPassword => 'Senha do backup';

  @override
  String get desktopServerBackupPasswordHint => 'Com esta senha o backup é criptografado e restaurado em qualquer dispositivo. Memorize-a — sem ela o backup é inútil e não pode ser recuperada.';

  @override
  String get desktopServerBackupRepeat => 'Repita a senha';

  @override
  String get desktopServerBackupCreate => 'Criar o backup';

  @override
  String get desktopServerBackupTitle => 'Backup no servidor';

  @override
  String get desktopServerBackupHint => 'Uma cópia criptografada da conta no servidor do Secretly. É restaurada em qualquer dispositivo por “Restaurar do servidor” com o seu Secretly ID e a senha.';

  @override
  String get desktopServerBackupLoading => 'Enviando…';

  @override
  String get desktopServerBackupCreateOnServer => 'Criar um backup no servidor';

  @override
  String get desktopServerBackupUpdate => 'Atualizar o backup';

  @override
  String desktopFailedWith(Object error) {
    return 'Não foi possível: $error';
  }

  @override
  String get desktopStorageDeleteModelTitle => 'Excluir o modelo de reconhecimento?';

  @override
  String get desktopStorageDeleteModelBody => 'A transcrição de mensagens de voz vai parar de funcionar até o modelo ser baixado de novo.';

  @override
  String get desktopStorageModelDeleted => 'O modelo foi excluído';

  @override
  String desktopStorageDeleteFailed(Object error) {
    return 'Não foi possível excluir: $error';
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
  String get desktopStorageUsageHint => 'Cache e mídia neste dispositivo';

  @override
  String desktopStorageClearHint(Object size) {
    return 'Serão liberados $size. As mensagens, os arquivos que você enviou e os recentes não são excluídos — não haveria de onde recuperá-los.';
  }

  @override
  String get desktopStorageClear => 'Limpar o cache';

  @override
  String get desktopStorageCounting => 'Calculando…';

  @override
  String get desktopStorageSpeechModel => 'Modelo de reconhecimento de fala';

  @override
  String get desktopStorageSpeechModelHint => 'Serve para transcrever mensagens de voz neste computador, sem enviar o áudio para lugar nenhum. Uma limpeza normal do cache NÃO o remove — é grande e é baixado à parte.';

  @override
  String get desktopStorageDeleteModel => 'Excluir o modelo';

  @override
  String desktopStorageMedia(Object size) {
    return 'Mídia · $size';
  }

  @override
  String desktopStorageVoice(Object size) {
    return 'Voz · $size';
  }

  @override
  String desktopStorageOther(Object size) {
    return 'Outros · $size';
  }

  @override
  String get desktopStorageFree => 'Livre';

  @override
  String desktopStorageTotal(Object size) {
    return 'Total · $size';
  }

  @override
  String desktopAboutVersion(Object version, Object build) {
    return 'Versão $version · compilação $build';
  }

  @override
  String get desktopAboutTagline => 'Um mensageiro criptografado de ponta a ponta. Sem publicidade. Código-fonte sob AGPL-3.0.';

  @override
  String get desktopAboutLicences => 'Licenças';

  @override
  String get desktopAboutWebsite => 'Site';

  @override
  String get desktopDangerTitle => 'Excluir a conta de forma irreversível?';

  @override
  String get desktopDangerBody => 'O perfil, as chaves, os dados locais e o histórico de mensagens serão excluídos neste e em outros dispositivos. Não há volta.';

  @override
  String get desktopDangerDeleting => 'Excluindo a conta…';

  @override
  String desktopDangerFailed(Object error) {
    return 'Não foi possível excluir a conta: $error';
  }

  @override
  String get desktopDangerSection => 'Exclusão da conta';

  @override
  String get desktopDangerDemo => 'Modo de demonstração · a exclusão não está disponível sem um perfil conectado.';

  @override
  String get desktopDangerEnterId => 'Digite o seu Secretly ID para confirmar';

  @override
  String desktopDangerEnterIdExact(Object id) {
    return 'Digite $id para confirmar';
  }

  @override
  String get desktopDangerAction => 'Excluir a conta';

  @override
  String get desktopDangerIrreversible => 'Esta ação é irreversível. Serão excluídos todos os seus dados, o histórico de mensagens e as chaves. Não há volta.';

  @override
  String get desktopSecurityE2ee => 'Criptografia de ponta a ponta';

  @override
  String get desktopSecurityE2eeHint => 'Mensagens, arquivos e chamadas individuais são criptografados no seu dispositivo, e as chaves nunca saem dos seus dispositivos. O servidor não consegue ler o conteúdo, mas vê dados de serviço, como quem escreve para quem e quando. A criptografia de ponta a ponta das chamadas em grupo está sendo ativada aos poucos: um cadeado na chamada indica que ela está ativa; sem ele, a chamada é criptografada apenas em trânsito.';

  @override
  String get desktopSecurityVerifiedDevices => 'Dispositivos verificados';

  @override
  String get desktopSecurityVerifiedHint => 'Enquanto estiver ligado, as mensagens não vão para os dispositivos não confirmados da outra pessoa. Protege contra substituição, mas uma mensagem pode não chegar até ela confirmar um novo. Só conversas individuais: não vale para grupos.';

  @override
  String get desktopSecurityOnlyVerified => 'Apenas dispositivos verificados';

  @override
  String get desktopSecurityBlocked => 'Os dispositivos não verificados são bloqueados';

  @override
  String get desktopSecurityAllDevices => 'As mensagens vão para todos os dispositivos da outra pessoa';

  @override
  String get desktopSecurityAppEntry => 'Entrada no aplicativo';

  @override
  String get desktopSecurityAppEntryHint => 'Uma senha ao abrir o Secretly e depois de a janela ficar escondida por mais de um minuto. Vale para este computador.';

  @override
  String get desktopSecurityPersonalScopeHint => 'Uma senha à parte para a categoria “Pessoais”. Sem ela, as conversas pessoais ficam abertas a quem tiver acesso a um computador desbloqueado.';

  @override
  String get desktopCallsInApp => 'Chamadas no aplicativo';

  @override
  String get desktopCallsInAppHint => 'Desligue para desativar as chamadas por completo';

  @override
  String get desktopCallsAccept => 'Aceitar chamadas recebidas';

  @override
  String get desktopCallsAcceptHint => 'Poderão ligar para você';

  @override
  String get desktopCallsDisabledHint => 'Indisponível enquanto as chamadas estiverem desligadas';

  @override
  String get desktopCallsScreenShare => 'Compartilhamento de tela';

  @override
  String get desktopCallsScreenShareHint => 'Receber a tela de outra pessoa é uma permissão à parte: pode aparecer algo que você não esperava ver.';

  @override
  String get desktopCallsAcceptScreenShare => 'Aceitar compartilhamento de tela';

  @override
  String get desktopAccountIdCopied => 'O Secretly ID foi copiado';

  @override
  String get desktopAccountIdHint => 'Este identificador é o que você compartilha para te encontrarem. Não contém número de telefone nem e-mail.';

  @override
  String get desktopAccountCopy => 'Copiar';

  @override
  String get desktopAccountProfile => 'Perfil';

  @override
  String get desktopAccountProfileHint => 'Nome, foto, status';

  @override
  String get desktopAccountOpenProfile => 'Abrir a página do perfil';

  @override
  String desktopScopePasswordFor(Object name) {
    return 'Senha para “$name”';
  }

  @override
  String get desktopScopeMin4 => 'Pelo menos 4 caracteres';

  @override
  String get desktopScopeOn => 'A proteção está ligada';

  @override
  String desktopScopeOnFailed(Object error) {
    return 'Não foi possível ligar: $error';
  }

  @override
  String get desktopScopeOff => 'A proteção está desligada';

  @override
  String desktopScopeOffFailed(Object error) {
    return 'Não foi possível desligar: $error';
  }

  @override
  String get desktopScopePasswordsDiffer => 'As senhas não coincidem';

  @override
  String get desktopScopeTitle => 'Proteção por senha';

  @override
  String get desktopScopeOnWithPassword => 'Ligada — senha';

  @override
  String get desktopScopeEnabled => 'Ligada';

  @override
  String get desktopScopeDisabled => 'Desligada';

  @override
  String get desktopScopeChangePassword => 'Trocar a senha';

  @override
  String get desktopScopeLockNow => 'Bloquear';

  @override
  String desktopBlockedUnblocked(Object name) {
    return '$name foi desbloqueado';
  }

  @override
  String desktopBlockedUnblockFailed(Object error) {
    return 'Não foi possível desbloquear: $error';
  }

  @override
  String get desktopBlockedTitle => 'Bloqueados';

  @override
  String get desktopBlockedEmptyHint => 'A lista está vazia. O bloqueio é feito pelo menu de uma conversa.';

  @override
  String get desktopBlockedHint => 'Estas pessoas não podem escrever nem ligar para você.';

  @override
  String get desktopBlockedNone => 'Ninguém está bloqueado';

  @override
  String get desktopSupportSent => 'A mensagem foi enviada';

  @override
  String get desktopSupportSendFailed => 'Não foi possível enviar. Verifique sua conexão.';

  @override
  String get desktopSupportUnavailable => 'O suporte está indisponível';

  @override
  String get desktopSupportUnavailableHint => 'O serviço de suporte está desligado agora. Tente mais tarde ou escreva pelo celular.';

  @override
  String get desktopSupportThread => 'A conversa com o suporte';

  @override
  String get desktopSupportThreadHint => 'As mensagens são criptografadas no seu dispositivo. O servidor guarda apenas texto cifrado — só o suporte pode ler a conversa.';

  @override
  String get desktopSupportNoReplies => 'Ainda não há respostas. Descreva o problema — a resposta chega aqui.';

  @override
  String get desktopSupportWrite => 'Escrever ao suporte';

  @override
  String get desktopSupportWriteHint => 'A versão da compilação e o identificador do dispositivo são anexados automaticamente — sem eles o problema é quase impossível de reproduzir.';

  @override
  String get desktopSupportDescribe => 'Descreva o que aconteceu';

  @override
  String get desktopSupportSending => 'Enviando…';

  @override
  String get desktopSupportSend => 'Enviar';

  @override
  String get desktopChatsEmptyHint => 'Comece a conversar no celular — as conversas sincronizam sozinhas para o computador';

  @override
  String get desktopChatsPickOne => 'Escolha uma conversa à esquerda';

  @override
  String desktopChatsSendFailed(Object error) {
    return 'Não foi possível enviar: $error';
  }

  @override
  String desktopChatsSendingTo(Object title) {
    return 'Enviando para “$title”';
  }

  @override
  String get desktopChatsFilterAll => 'Todos';

  @override
  String get desktopChatsFilterUnread => 'Não lidos';

  @override
  String get desktopChatsFilterGroups => 'Grupos';

  @override
  String get desktopChatsFilterArchive => 'Arquivo';

  @override
  String get desktopChatsFilterPersonal => 'Pessoais';

  @override
  String get desktopChatsRenameFolder => 'Renomear a pasta';

  @override
  String get desktopChatsDeleteFolder => 'Excluir a pasta';

  @override
  String desktopChatsRenameFailed(Object error) {
    return 'Não foi possível renomear: $error';
  }

  @override
  String desktopChatsDeleteFolderTitle(Object name) {
    return 'Excluir a pasta “$name”?';
  }

  @override
  String get desktopChatsDeleteFolderBody => 'As conversas ficam onde estão — só a pasta é excluída.';

  @override
  String desktopChatsDeleteFailed(Object error) {
    return 'Não foi possível excluir: $error';
  }

  @override
  String desktopChatsAddedToFolder(Object name) {
    return 'Adicionado a “$name”';
  }

  @override
  String desktopChatsRemovedFromFolder(Object name) {
    return 'Removido de “$name”';
  }

  @override
  String desktopChatsFolderChangeFailed(Object error) {
    return 'Não foi possível mudar a pasta: $error';
  }

  @override
  String desktopChatsFolderCreated(Object name) {
    return 'A pasta “$name” foi criada';
  }

  @override
  String desktopChatsFolderCreateFailed(Object error) {
    return 'Não foi possível criar a pasta: $error';
  }

  @override
  String get desktopChatsNewFolder => 'Pasta nova';

  @override
  String get desktopChatsFolderName => 'Nome da pasta';

  @override
  String desktopChatsRemoveFromFolder(Object name) {
    return 'Remover de “$name”';
  }

  @override
  String desktopChatsAddToFolder(Object name) {
    return 'Para a pasta “$name”';
  }

  @override
  String get desktopChatsNewFolderWithChat => 'Pasta nova com esta conversa…';

  @override
  String get desktopChatsRemoveFromPersonal => 'Remover de pessoais';

  @override
  String get desktopChatsAddToPersonal => 'Para pessoais';

  @override
  String get desktopChatsArchiveEmpty => 'O arquivo está vazio';

  @override
  String get desktopChatsNoPersonal => 'Não há conversas pessoais';

  @override
  String get desktopChatsPersonalLocked => 'As conversas pessoais estão protegidas por senha';

  @override
  String get desktopChatsAllRead => 'Tudo lido';

  @override
  String get desktopChatsFolderEmpty => 'Esta pasta ainda está vazia';

  @override
  String get desktopChatsNewChat => 'Conversa nova';

  @override
  String get desktopChatsNewRoom => 'Sala nova';

  @override
  String get desktopChatsStartFailed => 'Não foi possível iniciar a conversa: o perfil está indisponível';

  @override
  String get desktopChatsPhoto => 'Foto';

  @override
  String get desktopChatsVideo => 'Vídeo';

  @override
  String get desktopChatsAudio => 'Áudio';

  @override
  String get desktopChatsVoiceMessage => 'Mensagem de voz';

  @override
  String get desktopChatsVoiceShort => 'Voz';

  @override
  String get desktopChatsLink => 'Link';

  @override
  String get desktopChatsSticker => 'Figurinha';

  @override
  String desktopChatsStickerWith(Object label) {
    return 'Figurinha $label';
  }

  @override
  String desktopChatsPoll(Object question) {
    return '📊 Enquete: $question';
  }

  @override
  String get desktopChatsUnknown => 'desconhecido';

  @override
  String get desktopChatsMember => 'Membro';

  @override
  String get desktopChatsSoundOn => 'Ligar o som';

  @override
  String get desktopChatsSoundOff => 'Sem som';

  @override
  String get desktopMuteMenu => 'Silenciar…';

  @override
  String get desktopMuteFor1h => 'Por 1 hora';

  @override
  String get desktopMuteFor8h => 'Por 8 horas';

  @override
  String get desktopMuteFor2d => 'Por 2 dias';

  @override
  String get desktopMuteForever => 'Até eu reativar';

  @override
  String get desktopMuteMentionsOnly => 'Apenas menções';

  @override
  String get desktopChatsClearHistoryTitle => 'Limpar o histórico?';

  @override
  String desktopChatsClearHistoryBody(Object title) {
    return 'Todas as mensagens da conversa “$title” serão excluídas neste dispositivo.';
  }

  @override
  String get desktopChatsClear => 'Limpar';

  @override
  String get desktopChatsHistoryClearedBoth => 'O histórico foi limpo em ambos';

  @override
  String get desktopChatsHistoryCleared => 'O histórico foi limpo';

  @override
  String get desktopChatsDeleteChatTitle => 'Excluir a conversa?';

  @override
  String desktopChatsDeleteChatBody(Object title) {
    return 'A conversa “$title” será totalmente removida deste dispositivo.';
  }

  @override
  String get desktopRoomDeleteLeaveMenu => 'Excluir e sair';

  @override
  String desktopRoomDeleteLeaveTitle(String title) {
    return 'Excluir e sair de “$title”?';
  }

  @override
  String get desktopRoomDeleteLeaveBody => 'Você vai sair da sala e deixar de receber as mensagens, e a conversa será excluída deste computador. Só é possível voltar com um novo convite.';

  @override
  String get desktopRoomDeleteLeaveAction => 'Sair e excluir';

  @override
  String get desktopChatsRooms => 'Salas';

  @override
  String get desktopChatsGeneralTopic => 'Geral';

  @override
  String get desktopChatsNewTopicEllipsis => 'Tópico novo…';

  @override
  String desktopChatsBranch(Object title) {
    return 'Ramo “$title”';
  }

  @override
  String get desktopChatsRename => 'Renomear';

  @override
  String get desktopChatsIcon => 'Ícone';

  @override
  String get desktopChatsDeleteBranch => 'Excluir o ramo';

  @override
  String get desktopChatsBranchIcon => 'Ícone do ramo';

  @override
  String get desktopChatsBranchIconHint => 'O ícone substitui a cerquilha antes do nome. Os coloridos prometem o que há dentro: verde uma chamada, vermelho algo urgente. Os demais são cinzas para não competir com o nome.';

  @override
  String get desktopChatsHash => 'Cerquilha';

  @override
  String desktopChatsBranchFailed(Object error) {
    return 'Não foi possível alterar os ramos: $error';
  }

  @override
  String get desktopChatsNewTopic => 'Tópico novo';

  @override
  String get desktopChatsRenameTopic => 'Renomear o tópico';

  @override
  String get desktopChatsTopicName => 'Nome do tópico';

  @override
  String desktopChatsReactionFailed(Object error) {
    return 'Não foi possível salvar a reação: $error';
  }

  @override
  String desktopChatsReactionLocal(Object error) {
    return 'A reação foi aplicada localmente mas não chegou à outra pessoa: $error';
  }

  @override
  String get desktopChatsRevealFailed => 'Não foi possível mostrar o arquivo no Finder';

  @override
  String desktopChatsVideoOpenFailed(Object error) {
    return 'Não foi possível abrir o vídeo: $error';
  }

  @override
  String get desktopChatsVideoUnavailable => 'O vídeo está indisponível';

  @override
  String desktopChatsFileFetchFailed(Object error) {
    return 'Não foi possível obter o arquivo: $error';
  }

  @override
  String get desktopChatsSaveAttachment => 'Salvar o anexo';

  @override
  String get desktopChatsFileUnavailable => 'O arquivo está indisponível';

  @override
  String desktopChatsSaveFailed(Object error) {
    return 'Não foi possível salvar: $error';
  }

  @override
  String desktopChatsOpenFailedWith(Object error) {
    return 'Não foi possível abrir o arquivo: $error';
  }

  @override
  String get desktopChatsOpenFailed => 'Não foi possível abrir o arquivo';

  @override
  String desktopChatsOpenFailedShort(Object error) {
    return 'Não foi possível abrir: $error';
  }

  @override
  String get desktopFileRiskTitle => 'Abrir este arquivo?';

  @override
  String desktopFileRiskExtension(Object ext) {
    return 'Este arquivo tem a extensão $ext e pode executar um programa que prejudique seu computador. Abra-o somente se você confiar em quem enviou.';
  }

  @override
  String get desktopFileRiskNoExtension => 'Este arquivo não tem extensão, então seu computador pode executá-lo como um programa. Abra-o somente se você confiar em quem enviou.';

  @override
  String desktopFileRiskMismatch(Object ext) {
    return 'Quem enviou apresentou este arquivo como imagem, áudio, vídeo ou PDF, mas a extensão real é $ext. É assim que arquivos perigosos são disfarçados — abra-o somente se você confiar em quem enviou.';
  }

  @override
  String get desktopFileRiskShowInFolder => 'Mostrar na pasta';

  @override
  String get desktopFileRiskOpenAnyway => 'Abrir mesmo assim';

  @override
  String desktopChatsPlayFailed(Object error) {
    return 'Não foi possível reproduzir: $error';
  }

  @override
  String get desktopChatsNoCallPeer => 'Não foi possível determinar para quem ligar.';

  @override
  String get desktopChatsCallsNotReady => 'O serviço de chamadas não está pronto.';

  @override
  String get desktopChatsCallInProgress => 'Já há uma chamada em andamento.';

  @override
  String get desktopChatsEditFailed => 'Não foi possível editar a mensagem.';

  @override
  String get desktopChatsNoRecipient => 'Não foi possível determinar o destinatário.';

  @override
  String get desktopChatsDeleteMessageTitle => 'Excluir a mensagem?';

  @override
  String get desktopChatsDeleteMessagesTitle => 'Excluir as mensagens selecionadas?';

  @override
  String get desktopChatsDeleteOthersHint => 'As mensagens de outras pessoas serão excluídas apenas para você.';

  @override
  String get desktopChatsDeleteForAll => 'Excluir para todos';

  @override
  String get desktopChatsDeleteForMeOnly => 'Excluir apenas para mim';

  @override
  String get desktopChatsDeleteForMe => 'Excluir para mim';

  @override
  String get desktopChatsSavePrivacyBlocked => 'Esta mensagem não pode ser salva por restrições de privacidade.';

  @override
  String get desktopChatsNothingToSave => 'O anexo não foi baixado — não há nada para salvar';

  @override
  String get desktopChatsSavedPartly => 'Salvo nos Favoritos, mas não tudo';

  @override
  String get desktopChatsSaved => 'Salvo nos Favoritos';

  @override
  String get desktopChatsForwardPrivacyBlocked => 'Esta mensagem não pode ser encaminhada por restrições de privacidade.';

  @override
  String desktopChatsForwardFailed(Object error) {
    return 'Não foi possível encaminhar: $error';
  }

  @override
  String get desktopChatsNothingToForward => 'O anexo não foi baixado — não há nada para encaminhar';

  @override
  String desktopChatsForwardedPartly(Object title) {
    return 'Encaminhado para “$title”, mas não tudo';
  }

  @override
  String desktopChatsForwarded(Object title) {
    return 'Encaminhado para “$title”';
  }

  @override
  String desktopChatsFileNotSentElsewhere(Object text) {
    return 'O arquivo não foi enviado para a outra conversa: $text';
  }

  @override
  String get desktopChatsFileSendFailed => 'Não foi possível enviar o arquivo.';

  @override
  String desktopChatsPremiumFiles(Object text) {
    return '$text Com o Premium você pode enviar arquivos de até 1 GB.';
  }

  @override
  String get desktopChatsTypingEllipsis => 'digitando…';

  @override
  String get desktopChatsOnline => 'on-line';

  @override
  String desktopChatsSomeoneTyping(Object name) {
    return '$name está digitando';
  }

  @override
  String get desktopChatsLoadingList => 'Obtendo a lista do armazenamento local.';

  @override
  String get desktopChatsWillAppear => 'As mensagens e chamadas aparecem aqui assim que você abrir uma conversa.';

  @override
  String get desktopRoomNoOpenHere => 'Não é possível abrir uma conversa daqui';

  @override
  String get desktopRoomIdCopied => 'O ID foi copiado';

  @override
  String get desktopRoomAwaiting => 'Aguardando aprovação';

  @override
  String get desktopRoomBlocked => 'Bloqueado';

  @override
  String get desktopRoomCopied => 'Copiado';

  @override
  String get desktopRoomChangeRole => 'Mudar o papel';

  @override
  String get desktopRoomTransfer => 'Transferir a propriedade';

  @override
  String get desktopRoomBlockMember => 'Bloquear';

  @override
  String get desktopRoomKick => 'Remover';

  @override
  String get desktopRoomKickTitle => 'Remover o membro?';

  @override
  String desktopRoomKickBody(Object name) {
    return '$name perderá o acesso à sala. Um novo convite o traz de volta.';
  }

  @override
  String get desktopRoomBlockTitle => 'Bloquear o membro?';

  @override
  String desktopRoomBlockBody(Object name) {
    return '$name não poderá voltar à sala, mesmo com convite, enquanto o bloqueio durar.';
  }

  @override
  String get desktopRoomTransferTitle => 'Transferir a propriedade da sala?';

  @override
  String desktopRoomTransferBody(Object name) {
    return '$name passa a proprietário e você a administrador. Só o novo proprietário pode desfazer.';
  }

  @override
  String get desktopRoomTransferAction => 'Transferir';

  @override
  String get desktopRoomClearTitle => 'Limpar o histórico?';

  @override
  String get desktopRoomClearBody => 'Todas as mensagens da sala serão excluídas neste dispositivo.';

  @override
  String get desktopRoomLeaveTitle => 'Sair da sala?';

  @override
  String get desktopRoomLeaveBody => 'Você deixará de receber mensagens. Para voltar é preciso um novo convite.';

  @override
  String get desktopRoomLeave => 'Sair';

  @override
  String get desktopRoomInvite => 'Convidar';

  @override
  String get desktopRoomCopyId => 'Copiar o ID da sala';

  @override
  String get desktopRoomMuteOff => 'Desligar as notificações';

  @override
  String get desktopRoomUnarchive => 'Tirar do arquivo';

  @override
  String get desktopRoomLeaveRoom => 'Sair da sala';

  @override
  String get desktopRoomUntitled => 'Sem nome';

  @override
  String get desktopRoomCopyInvite => 'Copiar o convite';

  @override
  String get desktopRoomInviteCardTitle => 'Convite para sala';

  @override
  String get desktopRoomInviteCardHint => 'Abra o cartão para ver a sala e entrar.';

  @override
  String get desktopRoomInviteAlreadyMember => 'Você já está na sala';

  @override
  String get desktopRoomInviteApprovalRequired => 'Aprovação necessária';

  @override
  String get desktopRoomInviteDirectJoin => 'Entrada direta';

  @override
  String get desktopRoomInviteWithHistory => 'com histórico';

  @override
  String get desktopRoomInviteWithoutHistory => 'sem histórico';

  @override
  String desktopRoomInviteInvitedBy(String name) {
    return 'Convite de $name';
  }

  @override
  String get desktopRoomInviteHistoryOn => 'Histórico para novos membros ativado';

  @override
  String get desktopRoomInviteHistoryOff => 'Histórico para novos membros desativado';

  @override
  String get desktopRoomInviteJoin => 'Entrar';

  @override
  String get desktopRoomInviteRequestAccess => 'Pedir acesso';

  @override
  String get desktopRoomInviteOpenRequest => 'Abrir pedido';

  @override
  String get desktopRoomInviteOpenRoom => 'Abrir sala';

  @override
  String desktopRoomInviteReplyQuote(String title) {
    return 'Convite para “$title”';
  }

  @override
  String get desktopRoomSound => 'Som';

  @override
  String get desktopRoomTabInfo => 'Info';

  @override
  String get desktopRoomTabMembers => 'Membros';

  @override
  String get desktopRoomTabMedia => 'Mídia';

  @override
  String get desktopRoomTopics => 'TÓPICOS';

  @override
  String desktopRoomTopicsCount(Object count) {
    return 'TÓPICOS · $count';
  }

  @override
  String get desktopRoomDescription => 'Descrição';

  @override
  String get desktopRoomNotes => 'NOTAS';

  @override
  String get desktopRoomInformation => 'Informação';

  @override
  String get desktopRoomId => 'ID da sala';

  @override
  String get desktopRoomInviteLink => 'Link de convite · clique para copiar';

  @override
  String get desktopRoomFavouriteHint => 'Um bloco na barra e um lugar no topo da lista';

  @override
  String get desktopRoomArchiveHint => 'Ocultar a sala da lista principal';

  @override
  String get desktopRoomNoMembers => 'Sem membros';

  @override
  String desktopRoomMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count membros',
      one: '$count membro',
    );
    return '$_temp0';
  }

  @override
  String get desktopRoomNobodyFound => 'Ninguém encontrado';

  @override
  String get desktopRoomMembersUnavailable => 'A lista de membros está indisponível.';

  @override
  String get desktopRoomInCall => 'NA CHAMADA';

  @override
  String get desktopRoomOnline => 'ON-LINE';

  @override
  String get desktopRoomOffline => 'OFF-LINE';

  @override
  String get desktopRoomShowAllMembers => 'Mostrar todos';

  @override
  String desktopRoomMoreHidden(Object count) {
    return 'Mais $count — use a busca acima';
  }

  @override
  String get desktopRoomSearchMember => 'Buscar um membro';

  @override
  String get desktopRoomJoinRequests => 'Pedidos de entrada';

  @override
  String get desktopRoomAccept => 'Aceitar';

  @override
  String get desktopRoomDecline => 'Recusar';

  @override
  String get desktopRoomRoleOwner => 'Proprietário';

  @override
  String get desktopRoomRoleAdmin => 'Administrador';

  @override
  String get desktopRoomRoleModerator => 'Moderador';

  @override
  String get desktopRoomRoleRestricted => 'Restrito';

  @override
  String get desktopRoomRoleGuest => 'Convidado';

  @override
  String get desktopContactBlockTitle => 'Bloquear?';

  @override
  String get desktopContactUnblockTitle => 'Desbloquear?';

  @override
  String get desktopContactBlockBody => 'Esta pessoa não poderá mais enviar mensagens nem ligar para você.';

  @override
  String get desktopContactUnblockBody => 'Esta pessoa poderá voltar a falar com você.';

  @override
  String get desktopContactBlock => 'Bloquear';

  @override
  String get desktopContactCallsNotReady => 'O serviço de chamadas ainda não está pronto';

  @override
  String get desktopContactCallInProgress => 'Já há uma chamada em andamento';

  @override
  String desktopContactCallFailed(Object error) {
    return 'Não foi possível iniciar a chamada: $error';
  }

  @override
  String get desktopContactAutoDelete => 'Exclusão automática de mensagens';

  @override
  String get desktopContactAutoDeleteUpdated => 'A exclusão automática foi atualizada';

  @override
  String get desktopContactClearBody => 'Todas as mensagens desta conversa serão excluídas neste dispositivo.';

  @override
  String get desktopContactDeleteBody => 'A conversa será totalmente removida deste dispositivo.';

  @override
  String get desktopContactOff => 'Desligado';

  @override
  String get desktopContactDisable => 'Desligar';

  @override
  String get desktopContactDay1 => '1 dia';

  @override
  String get desktopContactDays7 => '7 dias';

  @override
  String get desktopContactDays30 => '30 dias';

  @override
  String get desktopContactHour1 => '1 hora';

  @override
  String desktopContactMinutes(Object value) {
    return '$value min';
  }

  @override
  String get desktopContactOffline => 'off-line';

  @override
  String desktopContactSeenAt(Object time) {
    return 'visto às $time';
  }

  @override
  String get desktopContactSeenYesterday => 'visto ontem';

  @override
  String desktopContactSeenOn(Object date) {
    return 'visto em $date';
  }

  @override
  String get desktopContactCopyId => 'Copiar o ID';

  @override
  String get desktopContactCopyIdShort => 'Copiar ID';

  @override
  String get desktopContactDisappearing => 'Exclusão automática nos meus dispositivos';

  @override
  String get desktopContactDeleteChat => 'Excluir a conversa';

  @override
  String get desktopContactCall => 'Chamada';

  @override
  String get desktopContactBlockShort => 'Bloq.';

  @override
  String get desktopContactSecurity => 'Segurança';

  @override
  String get desktopContactVerify => 'Verificar o contato';

  @override
  String get desktopContactArchiveHint => 'Ocultar a conversa da lista principal';

  @override
  String get desktopThreadMessageHint => 'Mensagem…';

  @override
  String get desktopThreadPasteFailed => 'Não foi possível colar a imagem';

  @override
  String get desktopThreadNoScheduleEdit => 'Uma edição não pode ser agendada — altera algo já enviado';

  @override
  String desktopThreadWillLeave(Object when) {
    return 'Sairá $when';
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
    return 'Selecionados: $count';
  }

  @override
  String get desktopThreadDisappearingOn => 'A exclusão automática está ligada — apenas nos meus dispositivos';

  @override
  String get desktopThreadCallAction => 'Ligar';

  @override
  String get desktopThreadCallRoom => 'Chamada em grupo';

  @override
  String get desktopThreadVideoCall => 'Videochamada';

  @override
  String get desktopThreadSearchShortcut => 'Buscar na conversa  Cmd F';

  @override
  String get desktopThreadHideDetails => 'Ocultar os detalhes';

  @override
  String get desktopThreadShowDetails => 'Mostrar os detalhes';

  @override
  String get desktopThreadMore => 'Mais';

  @override
  String get desktopThreadPinned => 'Mensagem fixada';

  @override
  String get desktopThreadNoMatches => 'sem correspondências';

  @override
  String get desktopThreadSearchHint => 'Buscar na conversa…';

  @override
  String get desktopThreadPrevMatch => 'Anterior (Shift F3)';

  @override
  String get desktopThreadNextMatch => 'Próximo (F3)';

  @override
  String get desktopThreadCloseEsc => 'Fechar (Esc)';

  @override
  String get desktopThreadNewMessages => 'Mensagens novas';

  @override
  String desktopThreadUnreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count não lidas',
      one: '$count não lida',
    );
    return '$_temp0';
  }

  @override
  String get desktopThreadToday => 'Hoje';

  @override
  String get desktopThreadYesterday => 'Ontem';

  @override
  String get desktopProfileEmojiStatus => 'Status com emoji';

  @override
  String get desktopProfileClearStatus => 'Remover o status';

  @override
  String get desktopProfileEmojiStatusPremiumOnly => 'O status com emoji faz parte do Premium; a assinatura é feita no app do celular';

  @override
  String get desktopProfileCosmeticPremiumOnly => 'Esta moldura ou capa faz parte do Premium; a assinatura é feita no app do celular';

  @override
  String desktopProfileApplyFailed(Object error) {
    return 'Não foi possível aplicar: $error';
  }

  @override
  String get desktopProfileAvatarFrame => 'Moldura do avatar';

  @override
  String get desktopProfileCover => 'Capa do perfil';

  @override
  String get desktopProfileNoFrame => 'Sem moldura';

  @override
  String get desktopProfileNoCover => 'Sem capa';

  @override
  String get desktopProfileReadFailed => 'Não foi possível ler o arquivo';

  @override
  String get desktopProfilePhotoUpdated => 'A foto de perfil foi atualizada';

  @override
  String desktopProfilePhotoFailed(Object error) {
    return 'Não foi possível atualizar a foto: $error';
  }

  @override
  String desktopProfilePhotoRemoveFailed(Object error) {
    return 'Não foi possível remover a foto: $error';
  }

  @override
  String get desktopProfileMine => 'Meu perfil';

  @override
  String get desktopProfileEdit => 'Editar';

  @override
  String get desktopProfileName => 'Nome';

  @override
  String get desktopProfileChangePhoto => 'Trocar a foto';

  @override
  String get desktopProfileFrameShort => 'Moldura';

  @override
  String get desktopProfileCoverShort => 'Capa';

  @override
  String get desktopProfileStatus => 'Status';

  @override
  String get desktopProfileAppearanceHint => 'Tema, acento e papel de parede da conversa';

  @override
  String get desktopProfileAbout => 'Sobre mim';

  @override
  String get desktopProfileEmpty => 'Não preenchido';

  @override
  String get desktopProfilePhoto => 'Foto de perfil';

  @override
  String get desktopProfileReplacePhoto => 'Substituir a foto';

  @override
  String get desktopProfilePickPhoto => 'Escolher uma foto';

  @override
  String get desktopProfilePickedHere => 'Escolhida neste computador';

  @override
  String get desktopProfileSyncedWithPhone => 'Sincronizada com o celular';

  @override
  String get desktopProfileNotPicked => 'Não escolhida';

  @override
  String get desktopProfileRemovePhoto => 'Remover a foto';

  @override
  String get desktopProfileInitialsStay => 'Ficam as iniciais';

  @override
  String get desktopAvatarOpen => 'Abrir foto';

  @override
  String get desktopAvatarCropTitle => 'Recortar foto';

  @override
  String get desktopAvatarCropHint => 'Arraste a foto; a roda do mouse dá zoom';

  @override
  String get desktopAvatarRemoveConfirmTitle => 'Excluir a foto?';

  @override
  String get desktopAvatarRemoveConfirmBody => 'No lugar da foto aparecerão as iniciais.';

  @override
  String get desktopAvatarRemoveOnPhone => 'Excluir no celular';

  @override
  String get desktopRoomPhotoUpdated => 'Foto do grupo atualizada';

  @override
  String get desktopRoomPhotoRemoved => 'Foto do grupo removida';

  @override
  String desktopRoomPhotoFailed(String error) {
    return 'Não foi possível alterar a foto do grupo: $error';
  }

  @override
  String get desktopProfileAccount => 'Conta';

  @override
  String get desktopProfileRecovery => 'Recuperação';

  @override
  String get desktopProfileRecoveryHint => 'Este computador está conectado ao celular e não guarda a própria frase de recuperação: o backup e o kit de recuperação devolvem a conta.';

  @override
  String get desktopProfileDevicesHint => 'Computadores e celulares conectados';

  @override
  String get desktopProfileFrameCaps => 'MOLDURA DO AVATAR';

  @override
  String get desktopGalleryMedia => 'Mídia';

  @override
  String get desktopGalleryFiles => 'Arquivos';

  @override
  String get desktopGalleryLinks => 'Links';

  @override
  String get desktopGalleryNoMedia => 'Sem mídia';

  @override
  String get desktopGalleryNoFiles => 'Sem arquivos';

  @override
  String get desktopGalleryNoAudio => 'Sem áudio';

  @override
  String get desktopGalleryLoadFailed => 'Não foi possível carregar os anexos';

  @override
  String get desktopGalleryRetry => 'Tentar de novo';

  @override
  String get desktopSendMediaDroppedOnSwitch => 'Os arquivos não foram enviados — a janela de envio fechou ao trocar de conversa.';

  @override
  String get desktopGalleryNoLinks => 'Sem links';

  @override
  String get desktopGalleryPathCopied => 'O caminho foi copiado';

  @override
  String get desktopGalleryOpen => 'Abrir';

  @override
  String get desktopGalleryView => 'Ver';

  @override
  String get desktopGalleryOpenInSystem => 'Abrir no sistema';

  @override
  String get desktopGalleryRevealFinder => 'Mostrar no Finder';

  @override
  String get desktopGalleryRevealExplorer => 'Mostrar no Explorador';

  @override
  String get desktopGalleryOpenFolder => 'Abrir a pasta';

  @override
  String get desktopGalleryCopyPath => 'Copiar o caminho';

  @override
  String desktopGalleryBytes(Object value) {
    return '$value B';
  }

  @override
  String get desktopGalleryZeroBytes => '0 B';

  @override
  String desktopOutgoingFolderSingle(Object name) {
    return 'a pasta “$name” não pode ser enviada';
  }

  @override
  String get desktopOutgoingFoldersMany => 'as pastas não podem ser enviadas';

  @override
  String desktopOutgoingTooLargeOne(Object name, Object limit) {
    return '“$name” é maior que $limit MB';
  }

  @override
  String desktopOutgoingTooLargeMany(int count, Object limit) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos são maiores que $limit MB',
      one: '$count arquivo é maior que $limit MB',
    );
    return '$_temp0';
  }

  @override
  String desktopOutgoingEmptyOne(Object name) {
    return '“$name” está vazio';
  }

  @override
  String desktopOutgoingEmptyMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos estão vazios',
      one: '$count arquivo está vazio',
    );
    return '$_temp0';
  }

  @override
  String desktopOutgoingUnreadableOne(Object name) {
    return 'não foi possível ler “$name”';
  }

  @override
  String desktopOutgoingUnreadableMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos não puderam ser lidos',
      one: '$count arquivo não pôde ser lido',
    );
    return '$_temp0';
  }

  @override
  String get desktopOutgoingSending => 'Envio';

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
    return '$count mídias';
  }

  @override
  String desktopOutgoingAudios(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count áudios',
      one: '$count áudios',
    );
    return '$_temp0';
  }

  @override
  String desktopOutgoingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos',
      one: '$count arquivos',
    );
    return '$_temp0';
  }

  @override
  String get desktopCallsPickOne => 'Escolha uma chamada à esquerda';

  @override
  String get desktopCallsPickHint => 'Aqui aparecem os detalhes e um botão para ligar de volta';

  @override
  String get desktopCallsNone => 'Ainda não há chamadas';

  @override
  String get desktopCallsNoneHint => 'O histórico aparece depois da primeira chamada';

  @override
  String get desktopCallsOutgoing => 'Efetuada';

  @override
  String get desktopCallsIncoming => 'Recebida';

  @override
  String get desktopCallsGroup => 'em grupo';

  @override
  String get desktopCallsVideoKind => 'vídeo';

  @override
  String get desktopCallsAudioKind => 'áudio';

  @override
  String get desktopCallsMissed => 'perdida';

  @override
  String desktopPhotoCopyFailed(Object error) {
    return 'Não foi possível copiar: $error';
  }

  @override
  String get desktopPhotoSave => 'Salvar a foto';

  @override
  String get desktopPhotoSaved => 'Salvo';

  @override
  String desktopPhotoRevealFailed(Object error) {
    return 'Não foi possível mostrar no Finder: $error';
  }

  @override
  String get desktopPhotoLoadFailed => 'Não foi possível carregar';

  @override
  String get desktopPhotoZoomOut => 'Reduzir';

  @override
  String get desktopPhotoZoomReset => 'Redefinir o zoom';

  @override
  String get desktopPhotoZoomIn => 'Ampliar';

  @override
  String get desktopPhotoCopy => 'Copiar';

  @override
  String desktopBubbleForwardedFrom(Object from) {
    return 'Encaminhado de $from';
  }

  @override
  String get desktopBubbleAudioFile => 'Arquivo de áudio';

  @override
  String get desktopBubbleTranslating => 'Traduzindo…';

  @override
  String get desktopBubbleTranslation => 'TRADUÇÃO';

  @override
  String get desktopBubbleEdited => 'editado';

  @override
  String get desktopBubbleMoreReactions => 'Mais reações';

  @override
  String get desktopBubbleRoleOwner => 'proprietário';

  @override
  String get desktopBubbleRoleAdmin => 'admin';

  @override
  String get desktopBubbleRoleMod => 'mod';

  @override
  String get desktopBubbleSpeed => 'Velocidade de reprodução';

  @override
  String get desktopSpotlightGoChats => 'Ir para as conversas';

  @override
  String get desktopSpotlightGoRooms => 'Ir para as salas';

  @override
  String get desktopSpotlightGoContacts => 'Ir para os contatos';

  @override
  String get desktopSpotlightGoCalls => 'Ir para as chamadas';

  @override
  String get desktopSpotlightSelect => 'selecionar';

  @override
  String get desktopSpotlightOpen => 'abrir';

  @override
  String get desktopSpotlightClose => 'fechar';

  @override
  String get desktopSpotlightRoom => 'Sala';

  @override
  String get desktopSpotlightMessage => 'Mensagem';

  @override
  String get desktopSpotlightCommand => 'Comando';

  @override
  String get desktopComposerCancelRec => 'Cancelar a gravação';

  @override
  String desktopComposerRecording(Object time) {
    return 'Gravando  $time';
  }

  @override
  String get desktopComposerSendVoice => 'Enviar a mensagem de voz';

  @override
  String get desktopComposerAttach => 'Anexar';

  @override
  String get desktopComposerEmoji => 'Emoji e figurinhas';

  @override
  String get desktopComposerRecordVoice => 'Gravar uma mensagem de voz';

  @override
  String get desktopComposerVoiceUnsupported => 'Não é possível gravar mensagens de voz neste computador.';

  @override
  String get desktopComposerEnterSends => 'Enter envia · Shift+Enter quebra a linha';

  @override
  String get desktopComposerEnterNewline => 'Enter quebra a linha · Shift+Enter envia';

  @override
  String get desktopComposerEditing => 'Edição';

  @override
  String desktopComposerReplyTo(Object name) {
    return 'Resposta · $name';
  }

  @override
  String get desktopComposerCancelAction => 'Cancelar';

  @override
  String get desktopComposerSendHint => 'Enviar · Enter\nBotão direito para enviar depois';

  @override
  String get desktopComposerWriteFirst => 'Escreva primeiro uma mensagem';

  @override
  String desktopComposerToTopic(Object title) {
    return 'para o tópico “$title”';
  }

  @override
  String get desktopShortcutsNavigation => 'Navegação';

  @override
  String get desktopShortcutsTabs => 'Conversas · Salas · Chamadas · Contatos';

  @override
  String get desktopShortcutsSearchAll => 'Buscar em conversas e mensagens';

  @override
  String get desktopShortcutsPrevNext => 'Conversa anterior / próxima';

  @override
  String get desktopShortcutsInChat => 'Em uma conversa';

  @override
  String get desktopShortcutsFindHere => 'Buscar nesta conversa';

  @override
  String get desktopShortcutsSend => 'Enviar (configurável)';

  @override
  String get desktopShortcutsNewline => 'Quebra de linha';

  @override
  String get desktopShortcutsPaste => 'Colar uma imagem da área de transferência';

  @override
  String get desktopShortcutsApp => 'Aplicativo';

  @override
  String get desktopShortcutsThisHelp => 'Esta ajuda';

  @override
  String get desktopShortcutsCloseWindow => 'Fechar a janela ou a busca';

  @override
  String get desktopShortcutsTray => 'Minimizar para a bandeja';

  @override
  String get desktopShortcutsTitle => 'Atalhos de teclado';

  @override
  String get desktopShortcutsUnread => 'Conversa não lida anterior / próxima';

  @override
  String get desktopShortcutsFolders => 'Pasta anterior / próxima';

  @override
  String get desktopShortcutsMute => 'Silenciar / reativar o som da conversa';

  @override
  String get desktopShortcutsCloseChat => 'Fechar o painel e depois a conversa';

  @override
  String get desktopChatMutedToast => 'Conversa silenciada';

  @override
  String get desktopChatUnmutedToast => 'Som da conversa reativado';

  @override
  String get desktopChatsFolderReadAll => 'Marcar tudo como lido';

  @override
  String get desktopMediaCancelSend => 'Cancelar o envio';

  @override
  String get desktopMenuRetrySend => 'Tentar enviar novamente';

  @override
  String get desktopVoiceNotSent => 'Mensagem de voz não enviada';

  @override
  String get desktopContactsGlobalSearch => 'Pesquisa global';

  @override
  String get desktopSettingsNetworkSubtitle => 'Proxy, Tor e rotas alternativas para os servidores';

  @override
  String get desktopSettingsNetworkKeywords => 'rede, proxy, socks, tor, orbot, vpn, bloqueio, espelho, sem internet, conexão';

  @override
  String get desktopNetworkOpen => 'Configurar a rede…';

  @override
  String get desktopProxyLinkTitle => 'Usar este proxy?';

  @override
  String desktopProxyLinkBody(String host) {
    return 'Quando os servidores do Secretly não estiverem acessíveis diretamente, o app vai passar por $host. O dono do proxy não vê o conteúdo, mas vê que você usa o Secretly.';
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
      other: '$count chamadas perdidas',
      one: '$count chamada perdida',
    );
    return '$_temp0';
  }

  @override
  String get desktopOwnDeviceRemoved => 'Este dispositivo foi desconectado da sua conta. Novas mensagens não chegam mais aqui. As conversas no dispositivo foram mantidas.';

  @override
  String get desktopThreadMessageGone => 'Mensagem não encontrada — pode ter sido excluída';

  @override
  String desktopThreadPinnedOf(int index, int total) {
    return 'Fixada $index de $total';
  }

  @override
  String get desktopSendSpoilerOn => 'Ocultar com spoiler';

  @override
  String get desktopSendSpoilerOff => 'Remover spoiler';

  @override
  String get desktopSendViewOnceOn => 'Visualização única';

  @override
  String get desktopSendViewOnceOff => 'Visualização normal';

  @override
  String get desktopSendCaptionAbove => 'Legenda acima do conteúdo';

  @override
  String get desktopSendCaptionBelow => 'Legenda abaixo do conteúdo';

  @override
  String get desktopMediaSending => 'Enviando…';

  @override
  String desktopMediaSendingOf(Object total) {
    return 'Enviando… · $total';
  }

  @override
  String get desktopMediaRetryDownload => 'Repetir o download';

  @override
  String get desktopMediaImage => 'Imagem';

  @override
  String desktopMediaDownloading(Object size) {
    return 'Baixando… · $size';
  }

  @override
  String get desktopMediaDownload => 'Baixar';

  @override
  String get desktopSendAsMedia => 'Enviar como mídia';

  @override
  String get desktopSendAsFiles => 'Enviar como arquivos';

  @override
  String get desktopSendUngroup => 'Não agrupar';

  @override
  String get desktopSendGroup => 'Agrupar';

  @override
  String get desktopSendAddFiles => 'Adicionar arquivos…';

  @override
  String get desktopSendDropHere => 'Solte para adicionar';

  @override
  String get desktopSendCloseEsc => 'Fechar · Esc';

  @override
  String desktopSendToDestination(Object destination) {
    return 'para “$destination”';
  }

  @override
  String get desktopSendCaptionHint => 'Adicionar uma legenda…';

  @override
  String get desktopSendEmoji => 'Emoji';

  @override
  String get desktopSendRemove => 'Remover';

  @override
  String get desktopSendEnter => 'Enviar · Enter';

  @override
  String get desktopSendShiftEnter => 'Enviar · Shift+Enter';

  @override
  String get desktopCallCtlShareStop => 'Parar o compartilhamento';

  @override
  String get desktopCallCtlShare => 'Compartilhamento de tela';

  @override
  String desktopAbsenceDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '$count dia',
    );
    return '$_temp0';
  }

  @override
  String desktopAbsencePastFanout(Object days) {
    return 'Este computador ficou sem conexão $days. Nesse tempo os remetentes pararam de criptografar mensagens para ele, e parte do histórico não vai chegar aqui. No celular está intacto — abra lá as conversas necessárias e o histórico recente é sincronizado.';
  }

  @override
  String desktopAbsenceWithinWindow(Object days) {
    return 'Este computador ficou sem conexão $days. As mensagens ficam uma semana no servidor, então parte delas pode não ter sido preservada para ele. No celular estão intactas.';
  }

  @override
  String get desktopAbsenceGotIt => 'Entendi';

  @override
  String get desktopNavContacts => 'Contatos';

  @override
  String get desktopChatNotFound => 'A conversa não foi encontrada';

  @override
  String desktopUnreadTitle(Object count) {
    return 'Secretly — $count não lidas';
  }

  @override
  String get desktopRoomsNone => 'Ainda não há salas';

  @override
  String get desktopRoomsNoneHint => 'Crie uma sala no celular — ela aparece aqui automaticamente';

  @override
  String get desktopRoomsPickOne => 'Escolha uma sala à esquerda';

  @override
  String get desktopScheduleTitle => 'Enviar depois';

  @override
  String get desktopScheduleInHour => 'Daqui a uma hora';

  @override
  String get desktopScheduleTonight => 'Hoje às 19:00';

  @override
  String get desktopScheduleTomorrow => 'Amanhã às 9:00';

  @override
  String get desktopScheduleInWeek => 'Daqui a uma semana';

  @override
  String desktopScheduleTodayAt(Object time) {
    return 'hoje às $time';
  }

  @override
  String desktopScheduleTomorrowAt(Object time) {
    return 'amanhã às $time';
  }

  @override
  String desktopScheduleOnAt(Object date, Object time) {
    return '$date às $time';
  }

  @override
  String get desktopScheduleHint => 'A mensagem sai sozinha no horário escolhido — mesmo com a janela fechada, será enviada na próxima inicialização.';

  @override
  String get desktopSchedulePickTime => 'Escolher o horário…';

  @override
  String get desktopDevicesSearching => 'Procurando dispositivos…';

  @override
  String get desktopDevicesNoCameras => 'Nenhuma câmera encontrada. Talvez o aplicativo não tenha acesso nas configurações do sistema.';

  @override
  String get desktopDevicesNoMics => 'Nenhum microfone encontrado. Talvez o aplicativo não tenha acesso nas configurações do sistema.';

  @override
  String get desktopDevicesOutputHint => 'Para onde sai o som se escolhe dentro da chamada — pelo sinal ao lado de “Microfone”. É aí que o aplicativo muda sozinho para os fones quando são conectados.';

  @override
  String get desktopDevicesSystemDefault => 'Como no sistema';

  @override
  String get desktopRailSettings => 'Configurações   Cmd ,';

  @override
  String get desktopRailConnected => 'Conectado';

  @override
  String get desktopRailConnecting => 'Conectando…';

  @override
  String get desktopRailOffline => 'Sem conexão';

  @override
  String desktopRailProfile(Object status) {
    return 'Perfil   Cmd P   ·   $status';
  }

  @override
  String get desktopEmojiSmileys => 'Sorrisos e emoções';

  @override
  String get desktopEmojiPeople => 'Pessoas e corpo';

  @override
  String get desktopEmojiNature => 'Natureza';

  @override
  String get desktopEmojiFood => 'Comida e bebida';

  @override
  String get desktopEmojiTravel => 'Viagens';

  @override
  String get desktopEmojiActivities => 'Atividades';

  @override
  String get desktopEmojiObjects => 'Objetos';

  @override
  String get desktopEmojiSymbols => 'Símbolos';

  @override
  String get desktopEmojiFlags => 'Bandeiras';

  @override
  String get desktopEmojiOther => 'Outros';

  @override
  String get desktopLockedTitle => 'O Secretly está bloqueado';

  @override
  String get desktopLockedTouchIdPrompt => 'Confirme a sua identidade com o Touch ID para continuar.';

  @override
  String get desktopLockedPasswordPrompt => 'Confirme com a palavra-passe do dispositivo para continuar.';

  @override
  String get desktopLockedUnlock => 'Desbloquear';

  @override
  String get desktopLockedWaiting => 'A aguardar confirmação…';

  @override
  String get desktopLockedFailed => 'Não foi possível confirmar a sua identidade.';

  @override
  String get desktopLockedNoService => 'O serviço de identidade não está disponível neste computador. Reinicie o Secretly ou o computador. Se não resolver, escreva ao suporte a partir do telemóvel.';

  @override
  String get desktopEmojiTabEmoji => 'Emojis';

  @override
  String get desktopEmojiTabStickers => 'Autocolantes';

  @override
  String get desktopEmojiRecents => 'Recentes';

  @override
  String get desktopEmojiNothingFound => 'Nada encontrado';

  @override
  String get desktopEmojiSearchHint => 'Procurar emojis';

  @override
  String get desktopStickersSearchHint => 'Procurar autocolantes';

  @override
  String get desktopGifSearchHint => 'Procurar GIFs';

  @override
  String get desktopGifUnavailable => 'Os GIFs não estão disponíveis nesta janela';

  @override
  String get desktopStickerPacksSoon => 'Packs de autocolantes em breve';

  @override
  String get desktopCallFullscreen => 'Ecrã inteiro';

  @override
  String get desktopCallPinWindow => 'Manter sobre as outras janelas';

  @override
  String get desktopCallUnpinWindow => 'Parar de manter por cima';

  @override
  String get desktopCallsOwnWindow => 'Chamada em uma janela separada';

  @override
  String get desktopCallsOwnWindowHint => 'A chamada abre em uma janela própria: dá para levá-la a outra tela ou mantê-la sobre outros apps.';

  @override
  String get desktopCallExitFullscreen => 'Sair do ecrã inteiro';

  @override
  String get desktopCallDialing => 'A chamar…';

  @override
  String get desktopCallEnded => 'Terminada';

  @override
  String desktopCallEncryptedFor(Object duration) {
    return 'Encriptada · $duration';
  }

  @override
  String get desktopCallReturn => 'Voltar';

  @override
  String get desktopCallInProgress => 'Chamada a decorrer';

  @override
  String desktopCallInProgressWith(Object title) {
    return 'Chamada a decorrer · $title';
  }

  @override
  String get desktopCallAnswer => 'Atender';

  @override
  String get desktopCallAnswerVideo => 'Atender com vídeo';

  @override
  String get desktopCallAnswerText => 'Por texto';

  @override
  String get desktopTimeYesterday => 'ontem';

  @override
  String get desktopForwardTitle => 'Reencaminhar para…';

  @override
  String get desktopForwardSearchHint => 'Procurar conversa ou sala';

  @override
  String get desktopForwardNoChats => 'Sem conversas disponíveis';

  @override
  String get desktopForwardKindDirect => 'Conversa direta';

  @override
  String get desktopContactsSearchHint => 'Procurar contactos';

  @override
  String get desktopContactsEmpty => 'Ainda ninguém. Adicione um contato por ID ou link de convite.';

  @override
  String desktopContactsNothingFor(Object query) {
    return 'Nada encontrado para «$query».';
  }

  @override
  String get desktopContactsPick => 'Escolha um contacto';

  @override
  String get desktopContactsCardRight => 'O cartão vai aparecer à direita.';

  @override
  String get desktopContactsWrite => 'Escrever mensagem';

  @override
  String get desktopVideoTitle => 'Vídeo';

  @override
  String get desktopViewerCloseEsc => 'Fechar  Esc';

  @override
  String get desktopVideoPlayFailed => 'Não foi possível reproduzir o vídeo';

  @override
  String get desktopKeySpace => 'Espaço';

  @override
  String get desktopWindowMinimize => 'Minimizar';

  @override
  String get desktopWindowMaximize => 'Maximizar';

  @override
  String get desktopWindowClose => 'Fechar';

  @override
  String get desktopWindowBack => 'Anterior';

  @override
  String get desktopWindowForward => 'Seguinte';

  @override
  String get desktopSearchEverything => 'Conversas, pessoas, mensagens, ficheiros';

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
  String get desktopSyncSyncing => 'A sincronizar…';

  @override
  String desktopSyncLoadingMessages(int count) {
    return 'Carregando mensagens · $count';
  }

  @override
  String get desktopSyncReconnecting => 'A reconectar…';

  @override
  String get desktopDetailsShare => 'Partilhar';

  @override
  String get desktopDetailsHide => 'Ocultar';

  @override
  String get desktopDetailsMore => 'Mais';

  @override
  String get desktopDetailsChangeCover => 'Mudar a capa';

  @override
  String desktopDetailsFrame(Object name) {
    return 'Moldura «$name»';
  }

  @override
  String get desktopApply => 'Aplicar';

  @override
  String get desktopAccentAppliesTo => 'Botões, seleções e anéis. O balão mantém o seu estilo — escolhe-se abaixo.';

  @override
  String get desktopTranslateUnknownSource => 'Não foi possível detetar o idioma da mensagem';

  @override
  String get desktopTranslateUnsupported => 'O tradutor do sistema não conhece este par de idiomas';

  @override
  String get desktopTranslateNeedsDownload => 'O idioma não foi transferido. Definições do Sistema → Geral → Idioma e região → Idiomas de tradução';

  @override
  String get desktopTranslateFailed => 'Não foi possível traduzir';

  @override
  String get desktopNewChatSearchHint => 'Procurar nos contactos';

  @override
  String get desktopNewChatNoContacts => 'Ainda sem contactos';

  @override
  String get desktopNewChatNobodyFound => 'Ninguém encontrado';

  @override
  String get desktopMentionEveryone => 'Todos os participantes';

  @override
  String get desktopMentionAdmins => 'Administradores';

  @override
  String get desktopMentionEveryoneHint => 'Chamar todos na sala';

  @override
  String get desktopMentionAdminsHint => 'Chamar o dono e os administradores';

  @override
  String desktopClearForPeer(Object name) {
    return 'Limpar também o histórico de $name';
  }

  @override
  String get desktopClearForPeerHint => 'As mensagens vão desaparecer no dispositivo dele e em todos os seus. Isto não pode ser anulado.';

  @override
  String get desktopRoomClearForAll => 'Também para todos os membros da sala';

  @override
  String get desktopRoomClearForAllHint => 'As mensagens também vão sumir para os outros. Não dá para desfazer.';

  @override
  String get desktopGifNoKey => 'GIFs indisponíveis: compilação sem chave GIPHY';

  @override
  String get desktopGifConnectionLost => 'A ligação caiu. Tente novamente';

  @override
  String get desktopNotesHint => 'O que reter desta conversa…';

  @override
  String get desktopNotesPrivate => 'Visível apenas para si. Não é enviado, não aparece na conversa e não entra na cópia de segurança — fica neste computador, na mesma base encriptada das mensagens.';

  @override
  String get desktopEmojiSearchShort => 'Procurar emojis…';

  @override
  String get desktopNotifOpen => 'Abrir';

  @override
  String get desktopLinkPreviewLoading => 'Pré-visualização do link…';

  @override
  String get desktopLinkPreviewOff => 'Sem pré-visualização';

  @override
  String get desktopDropToSend => 'Largue para enviar';

  @override
  String get desktopDropEncrypted => 'Os ficheiros são encriptados antes do envio';

  @override
  String get desktopDetailsPickChat => 'Escolha uma conversa';

  @override
  String get desktopDetailsEmptyHint => 'Os dados da pessoa ou da sala\nvão aparecer aqui.';

  @override
  String get desktopMemberWrite => 'Escrever';

  @override
  String get desktopShowPanel => 'Mostrar o painel';

  @override
  String get desktopHidePanel => 'Ocultar o painel';

  @override
  String get desktopNotifOff => 'As notificações estão desligadas';

  @override
  String get desktopSettingsSearchHint => 'Encontrar uma definição';

  @override
  String get desktopUnlockPrompt => 'Desbloquear o Secretly';

  @override
  String get desktopEnableLockPrompt => 'Confirme para ativar o bloqueio do Secretly';

  @override
  String get desktopRoomsNoneHintDot => 'Crie uma sala no telemóvel — vai aparecer aqui sozinha.';

  @override
  String get desktopSplashLoading => 'A carregar o perfil…';

  @override
  String get desktopStartupFailedTitle => 'Não foi possível iniciar o Secretly';

  @override
  String get desktopStartupFailedBody => 'Tente de novo. Se acontecer outra vez, o log de inicialização ajudará a encontrar a causa.';

  @override
  String get desktopStartupSlowTitle => 'A inicialização está demorando mais que o normal';

  @override
  String get desktopStartupSlowBody => 'Você pode esperar mais ou recomeçar.';

  @override
  String get desktopStartupRetry => 'Tentar de novo';

  @override
  String get desktopStartupOpenLogs => 'Abrir pasta de logs';

  @override
  String get desktopOutgoingOnePhoto => 'Foto';

  @override
  String get desktopOutgoingOneVideo => 'Vídeo';

  @override
  String get desktopOutgoingOneAudio => 'Áudio';

  @override
  String get desktopOutgoingOneFile => 'Arquivo';

  @override
  String get desktopMenuSettings => 'Ajustes…';

  @override
  String get desktopMenuEdit => 'Editar';

  @override
  String get desktopMenuUndo => 'Desfazer';

  @override
  String get desktopMenuRedo => 'Refazer';

  @override
  String get desktopMenuCut => 'Recortar';

  @override
  String get desktopMenuPaste => 'Colar';

  @override
  String get desktopMenuSelectAll => 'Selecionar tudo';

  @override
  String get desktopMenuView => 'Visualizar';

  @override
  String get desktopMenuWindow => 'Janela';

  @override
  String get desktopMenuHelp => 'Ajuda';

  @override
  String get desktopMenuWebsite => 'Site do Secretly';

  @override
  String get desktopContactsAddHint => 'ID do Secretly ou link de convite';

  @override
  String get desktopContactsAdded => 'Contato adicionado';

  @override
  String get desktopContactsRenamed => 'Nome salvo';

  @override
  String get desktopMenuCheckUpdates => 'Buscar atualizações…';

  @override
  String get desktopNotifBlockedTitle => 'O sistema não mostra as notificações do Secretly';

  @override
  String get desktopNotifBlockedBody => 'Os botões abaixo continuam funcionando, mas nada será mostrado: o sistema está bloqueando as notificações deste app. A janela fica oculta com frequência, e uma notificação é a única forma de saber de uma nova mensagem.';

  @override
  String get desktopNotifBlockedAction => 'Abrir Ajustes do Sistema';

  @override
  String get backupPwRequirements => 'Pelo menos 8 caracteres ASCII, uma letra maiúscula e um caractere especial. Sem espaços no início ou no fim.';

  @override
  String backupPwTooShort(int count) {
    return 'A senha deve ter pelo menos $count caracteres.';
  }

  @override
  String backupPwTooLong(int count) {
    return 'A senha não pode ter mais de $count caracteres.';
  }

  @override
  String get backupPwNonAscii => 'Use apenas letras latinas, dígitos e símbolos ASCII.';

  @override
  String get backupPwOuterSpace => 'Remova os espaços no início ou no fim da senha.';

  @override
  String get backupPwNeedUpper => 'Adicione pelo menos uma letra maiúscula A-Z.';

  @override
  String get backupPwNeedSpecial => 'Adicione pelo menos um caractere especial, por exemplo !, # ou ?.';

  @override
  String get desktopAuthGateTitle => 'O Secretly neste computador';

  @override
  String get desktopAuthGateSubtitle => 'Escolha como entrar';

  @override
  String get desktopAuthPhoneTitle => 'Entrar com o celular';

  @override
  String get desktopAuthPhoneBody => 'Se o Secretly já estiver no celular. As conversas e os contatos vêm para cá.';

  @override
  String get desktopAuthCreateTitle => 'Criar uma conta nova';

  @override
  String get desktopAuthCreateBody => 'Uma conta apenas neste computador. A assinatura só pode ser feita no app do celular.';

  @override
  String get desktopAuthRestoreTitle => 'Restaurar';

  @override
  String get desktopAuthRestoreBody => 'A partir de um kit de recuperação ou de uma cópia no servidor.';

  @override
  String get desktopAuthBack => 'Voltar';

  @override
  String get desktopAuthNameTitle => 'Como você se chama?';

  @override
  String get desktopAuthNameBody => 'As pessoas para quem você escrever verão este nome. Você pode alterá-lo quando quiser.';

  @override
  String get desktopAuthCreating => 'Criando a conta…';

  @override
  String desktopAuthCreateFailed(Object error) {
    return 'Não foi possível criar a conta: $error';
  }

  @override
  String get desktopAuthCheckClock => 'Verifique o relógio do computador: se estiver desacertado, o servidor rejeita a solicitação.';

  @override
  String get desktopAuthKitTitle => 'Guarde seu kit de recuperação';

  @override
  String get desktopAuthKitBody => 'É a única forma de recuperar a conta se o computador quebrar ou for perdido. O Secretly não tem e-mail nem número de telefone: sem o kit ninguém consegue restaurar a conta, nem nós.';

  @override
  String get desktopAuthKitAction => 'Criar o kit de recuperação';

  @override
  String get desktopAuthKitSaved => 'Kit salvo. Já é possível restaurar a conta.';

  @override
  String get desktopAuthContinue => 'Continuar';

  @override
  String get desktopAuthKitOptionTitle => 'Tenho um kit de recuperação';

  @override
  String get desktopAuthKitOptionBody => 'O caminho mais simples: o kit já contém seu Secretly ID.';

  @override
  String get desktopAuthKitPasteHint => 'Cole o conteúdo do kit';

  @override
  String get desktopAuthServerOptionTitle => 'Cópia no servidor';

  @override
  String get desktopAuthServerOptionBody => 'Você vai precisar do seu Secretly ID e da senha da cópia.';

  @override
  String get desktopAuthRestoring => 'Restaurando…';

  @override
  String desktopAuthRestoreFailed(Object error) {
    return 'Não foi possível restaurar: $error';
  }

  @override
  String get desktopAuthBackupNotFound => 'Não existe cópia no servidor para este Secretly ID.';

  @override
  String get desktopGeneralLaunchAtLogin => 'Abrir ao iniciar a sessão';

  @override
  String get desktopGeneralLaunchAtLoginOn => 'O Secretly abre sozinho e continua recebendo mensagens';

  @override
  String get desktopGeneralLaunchAtLoginOff => 'Enquanto o Secretly não estiver aberto, as mensagens não chegam a este computador';

  @override
  String get desktopGeneralLaunchNeedsApproval => 'A abertura automática está desativada nos Ajustes do Sistema, em «Itens de início»';

  @override
  String get desktopA11yStatusSending => 'Enviando';

  @override
  String get desktopA11yStatusScheduled => 'Agendado';

  @override
  String get desktopA11yStatusSent => 'Enviado';

  @override
  String get desktopA11yStatusDelivered => 'Entregue';

  @override
  String get desktopA11yStatusRead => 'Lido';

  @override
  String get desktopA11yStatusFailed => 'Não enviado';

  @override
  String get desktopA11yVoiceProgress => 'Reprodução da mensagem de voz';

  @override
  String get desktopViewerPagePrev => 'Página anterior';

  @override
  String get desktopViewerPageNext => 'Próxima página';

  @override
  String get desktopReactionsMore => 'Mais emojis';

  @override
  String get desktopReactionsCollapse => 'Recolher';

  @override
  String get desktopThreadScrollToBottom => 'Ir para as mensagens mais recentes';

  @override
  String get desktopViewerPrev => 'Anterior';

  @override
  String get desktopViewerNext => 'Próximo';

  @override
  String get desktopA11yPlay => 'Reproduzir';

  @override
  String get desktopA11yPause => 'Pausar';

  @override
  String get desktopA11yAudioProgress => 'Reprodução';

  @override
  String get desktopPlayerClose => 'Fechar player';

  @override
  String get desktopPlayerOpenSource => 'Ir para a mensagem';

  @override
  String desktopPlayerNowPlaying(String title) {
    return 'Tocando agora: $title';
  }

  @override
  String get desktopPlayerPrevious => 'Anterior';

  @override
  String get desktopPlayerNext => 'Próxima';

  @override
  String get desktopPlayerMore => 'Mais nesta conversa';

  @override
  String get desktopPlayerSpeed => 'Velocidade de reprodução';

  @override
  String get desktopPlayerSpeedNormal => 'Normal';

  @override
  String get desktopPlayerVolume => 'Volume';

  @override
  String get desktopUpdateNow => 'Atualizar';

  @override
  String desktopUpdateAvailable(String version) {
    return 'Versão $version disponível';
  }

  @override
  String desktopUpdateDownloading(int percent) {
    return 'Baixando $percent%';
  }

  @override
  String get desktopUpdateVerifying => 'Verificando…';

  @override
  String get desktopUpdateInstalling => 'Instalando…';

  @override
  String get desktopUpdateManual => 'Baixar do site';

  @override
  String get desktopUpdateFailedHint => 'Não foi possível instalar a atualização automaticamente. O instalador está no nosso site.';

  @override
  String get desktopCallExpand => 'Expandir a chamada';

  @override
  String get desktopCallMinimiseHint => 'Minimizar para uma minijanela';

  @override
  String get desktopCallOpenChat => 'Minimizar a chamada e abrir a conversa';

  @override
  String get desktopCallScreenShareFailed => 'Não foi possível compartilhar a tela';

  @override
  String get desktopCallScreenShareFailedMac => 'Não foi possível compartilhar a tela. Permita que o Secretly grave a tela: Ajustes do Sistema → Privacidade e Segurança → Gravação de Tela';

  @override
  String get desktopCallMediaCameraUnavailable => 'A câmera não está disponível: outro app está usando ou falta a permissão nos ajustes do sistema';

  @override
  String get desktopCallMediaMicUnavailable => 'O microfone não está disponível: verifique a permissão nos ajustes do sistema';

  @override
  String get desktopCallMediaScreenStopped => 'O compartilhamento de tela parou';

  @override
  String desktopCallMediaProblem(String detail) {
    return 'Problema de áudio ou vídeo: $detail';
  }

  @override
  String desktopCallEndedAfter(String duration) {
    return 'Chamada encerrada · $duration';
  }

  @override
  String desktopCallDirectWith(String name) {
    return 'Em chamada · $name';
  }

  @override
  String get desktopCallLeaveFailed => 'Não foi possível sair da chamada: o servidor não respondeu. Tente novamente.';

  @override
  String get desktopCallRemoveParticipant => 'Remover da chamada';

  @override
  String desktopCallRemoveParticipantTitle(String name) {
    return 'Remover $name da chamada?';
  }

  @override
  String get desktopCallRemoveParticipantBody => 'A pessoa sai da chamada. Pode voltar entrando de novo.';

  @override
  String get desktopCallRemoveFailed => 'Não foi possível remover da chamada';

  @override
  String get desktopCallLeaveTitle => 'Sair da chamada?';

  @override
  String get desktopCallEndForAll => 'Encerrar a chamada para todos';

  @override
  String get desktopCallEndForAllHint => 'Os outros participantes também saem da chamada.';

  @override
  String get desktopCallEndForAllFailed => 'Não foi possível encerrar a chamada para todos';

  @override
  String get desktopCallToggleFailed => 'Não foi possível alternar: o servidor não respondeu. Tente novamente.';

  @override
  String get desktopDiagTitle => 'Diagnóstico de entrega';

  @override
  String get desktopDiagHint => 'O que verificar quando as mensagens não chegam e o que nos enviar';

  @override
  String get desktopDiagQueues => 'FILAS';

  @override
  String get desktopDiagOutbox => 'Aguardando envio';

  @override
  String get desktopDiagStuck => 'Presos na chegada';

  @override
  String get desktopDiagReceipts => 'Confirmações na fila';

  @override
  String get desktopDiagNothingStuck => 'Nada está preso';

  @override
  String get desktopDiagConditions => 'CONDIÇÕES DE ENTREGA';

  @override
  String get desktopDiagClockOk => 'O relógio do computador coincide com o servidor';

  @override
  String desktopDiagClockSkew(Object delta) {
    return 'O relógio do computador está desviado $delta — o servidor pode recusar';
  }

  @override
  String get desktopDiagCopy => 'Copiar para o suporte';

  @override
  String get desktopAppearanceTextSize => 'Tamanho do texto';

  @override
  String get desktopThreadGoToDate => 'Ir para a data';

  @override
  String get desktopHotkeyGlobalShow => 'Mostrar o Secretly de qualquer lugar';

  @override
  String get desktopHotkeyGlobalHint => 'Desativado por padrão: o atalho é do sistema e seria tirado de outro aplicativo';

  @override
  String get desktopHotkeyGlobalTaken => 'Outro aplicativo já usa este atalho';

  @override
  String get desktopTrayOpen => 'Abrir o Secretly';

  @override
  String desktopTrayUnread(int count) {
    return '$count não lidas';
  }

  @override
  String get desktopTrayMute => 'Silenciar notificações';

  @override
  String get desktopTrayMuteHour => 'Por 1 hora';

  @override
  String get desktopTrayMuteEightHours => 'Por 8 horas';

  @override
  String get desktopTrayMuteForever => 'Até eu ativar de novo';

  @override
  String get desktopTrayUnmute => 'Reativar notificações';

  @override
  String desktopTrayMutedUntil(String time) {
    return 'Silenciado até $time';
  }

  @override
  String get desktopTrayQuit => 'Sair do Secretly';

  @override
  String get desktopTrayHintTitle => 'O Secretly continua rodando em segundo plano';

  @override
  String get desktopTrayHintBody => 'Mensagens e chamadas continuam chegando. O ícone fica ao lado do relógio — fixe-o para deixá-lo sempre visível.';

  @override
  String get desktopDevicesMicrophone => 'Microfone';

  @override
  String get desktopDevicesSpeakers => 'Alto-falantes e fones';

  @override
  String get desktopDevicesNoSpeakers => 'Nenhum alto-falante ou fone encontrado';

  @override
  String get desktopDevicesCamera => 'Câmera';

  @override
  String get desktopCallsSystemTitle => 'Sistema';

  @override
  String get desktopCallsSystemSound => 'Configurações de som do sistema';

  @override
  String get desktopCallsSystemSoundHint => 'Volume, dispositivo padrão e acesso ao microfone';

  @override
  String get desktopCallsOpenSystem => 'Abrir';

  @override
  String get desktopMicLevel => 'Nível do microfone';

  @override
  String get desktopMicLevelHint => 'Diga algo — a barra deve se mexer. O microfone só fica ligado enquanto esta seção está aberta, e o som não vai para lugar nenhum.';

  @override
  String get desktopMicNeedsAccess => 'O aplicativo ainda não tem permissão para usar o microfone.';

  @override
  String get desktopMicAllow => 'Permitir';

  @override
  String get desktopMicNoAccess => 'Sem acesso ao microfone. Permita nas configurações do sistema.';

  @override
  String get desktopMicOpenFailed => 'Não foi possível abrir o microfone. Talvez outro aplicativo o esteja usando ou o acesso esteja bloqueado.';

  @override
  String get desktopMicSystemFallback => 'Não foi possível abrir o microfone escolhido para o teste — mostramos o microfone do sistema.';

  @override
  String get desktopMediaOpenPrivacy => 'Abrir configurações';

  @override
  String get desktopMicTest => 'Testar o microfone';

  @override
  String get desktopMicTestHint => 'Grava 5 segundos e os reproduz nos alto-falantes escolhidos.';

  @override
  String get desktopMediaCheck => 'Testar';

  @override
  String get desktopMediaCheckStop => 'Parar';

  @override
  String desktopMicTestRecording(int seconds) {
    return 'Gravando — fale… $seconds s';
  }

  @override
  String get desktopMicTestPlaying => 'Reproduzindo a gravação…';

  @override
  String get desktopMediaPlaybackFailed => 'Não foi possível reproduzir o som.';

  @override
  String get desktopMediaPlaybackSystemOnly => 'O som foi reproduzido no dispositivo padrão do sistema: não foi possível abrir o escolhido para o teste.';

  @override
  String get desktopMediaBusyInCall => 'Há uma chamada em andamento — os testes estão desligados para não atrapalhar.';

  @override
  String get desktopSpeakerTest => 'Testar os alto-falantes';

  @override
  String get desktopSpeakerTestHint => 'Um toque curto no dispositivo escolhido.';

  @override
  String get desktopSpeakerTestPlaying => 'Tocando…';

  @override
  String get desktopCameraPreview => 'Testar a câmera';

  @override
  String get desktopCameraPreviewHint => 'A câmera só liga enquanto a pré-visualização está visível.';

  @override
  String get desktopCameraPreviewShow => 'Mostrar';

  @override
  String get desktopCameraPreviewHide => 'Ocultar';

  @override
  String get desktopCameraPreviewFailed => 'Não foi possível ligar a câmera. Talvez outro aplicativo a esteja usando ou o acesso esteja bloqueado.';

  @override
  String get desktopCameraMirror => 'Espelhar meu vídeo';

  @override
  String get desktopCameraMirrorHint => 'Só na sua tela, como num espelho. Os outros veem você normalmente.';

  @override
  String get desktopRingtoneTitle => 'Toque de chamada';

  @override
  String get desktopRingtoneVolume => 'Volume';

  @override
  String get desktopRingtoneVolumeHint => 'O volume do toque das chamadas recebidas neste computador.';

  @override
  String get desktopRingtoneListen => 'Ouvir';

  @override
  String get desktopRingtoneSilent => 'Sem som — só a janela vai avisar da chamada.';

  @override
  String get desktopRoomEditTitle => 'Editar grupo';

  @override
  String get desktopRoomEditName => 'Nome';

  @override
  String get desktopRoomEditNameHint => 'Nome do grupo';

  @override
  String get desktopRoomEditNameEmpty => 'Digite um nome';

  @override
  String get desktopRoomEditDescription => 'Descrição';

  @override
  String get desktopRoomEditDescriptionHint => 'Sobre o que é este grupo';

  @override
  String get desktopRoomEditPhotoChoose => 'Escolher foto…';

  @override
  String get desktopRoomEditPhotoRemove => 'Remover foto';

  @override
  String get desktopRoomEditSaved => 'Grupo atualizado';

  @override
  String get desktopRoomPermissionsMenu => 'Permissões';

  @override
  String get desktopRoomPermissionsTitle => 'Permissões dos membros';

  @override
  String get desktopRoomPermissionsSaved => 'Permissões salvas';

  @override
  String get desktopRoomPermMembersSection => 'O que os membros podem fazer';

  @override
  String get desktopRoomPermSendText => 'Enviar mensagens';

  @override
  String get desktopRoomPermSendMedia => 'Enviar fotos, vídeos e arquivos';

  @override
  String get desktopRoomPermPin => 'Fixar mensagens';

  @override
  String get desktopRoomPermAddMembers => 'Adicionar membros';

  @override
  String get desktopRoomAddMembers => 'Adicionar membros';

  @override
  String get desktopRoomAddMembersSearch => 'Nome ou Secretly ID';

  @override
  String get desktopRoomAddMembersAlready => 'Já está na sala';

  @override
  String get desktopRoomAddMembersNone => 'Ninguém encontrado';

  @override
  String get desktopRoomAddMembersNoContacts => 'Ainda não há contatos. Convide pessoas com um link.';

  @override
  String desktopRoomAddMembersAction(int count) {
    return 'Adicionar $count';
  }

  @override
  String desktopRoomMembersAdded(int count) {
    return 'Membros adicionados: $count';
  }

  @override
  String get desktopRoomInviteLinksMenu => 'Links de convite';

  @override
  String get desktopRoomAuditLog => 'Ações recentes';

  @override
  String get desktopRoomAuditLogEmpty => 'Ainda não aconteceu nada';

  @override
  String get desktopRoomAuditLogHint => 'Entradas, saídas, funções e configurações — como este computador as viu.';

  @override
  String get desktopRoomPermChangeInfo => 'Alterar nome, foto e descrição';

  @override
  String get desktopRoomPermChangeTag => 'Alterar a própria etiqueta';

  @override
  String get desktopRoomPermJoinSection => 'Entrada';

  @override
  String get desktopRoomPermApproval => 'Entrada só após aprovação';

  @override
  String get desktopRoomPermHistory => 'Histórico para novos membros';

  @override
  String get desktopRoomPermHistoryHint => 'Novos membros veem as mensagens enviadas antes de entrarem';

  @override
  String get desktopRoomPermReactions => 'Reações';

  @override
  String get desktopRoomReactionsAll => 'Todas';

  @override
  String get desktopRoomReactionsSome => 'Selecionadas';

  @override
  String get desktopRoomReactionsNone => 'Nenhuma';

  @override
  String get desktopRoomPermSlowMode => 'Modo lento';

  @override
  String get desktopRoomPermSlowModeHint => 'Com que frequência cada membro pode enviar uma mensagem';

  @override
  String get desktopRoomSlowOff => 'Desligado';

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
  String get desktopRoomDelete => 'Excluir grupo';

  @override
  String get desktopRoomDeleteTitle => 'Excluir o grupo para todos?';

  @override
  String desktopRoomDeleteBody(String title) {
    return '“$title” vai sumir para todos os membros junto com as mensagens. Não dá para desfazer.';
  }

  @override
  String get desktopRoomDeleted => 'Grupo excluído';

  @override
  String get desktopRoomOwnerLeaveTitle => 'Você é o dono do grupo';

  @override
  String get desktopRoomOwnerLeaveBody => 'Antes de sair, passe o grupo para outro membro — ou exclua-o para todos.';

  @override
  String get desktopRoomOwnerLeaveNoMembers => 'Não há mais ninguém no grupo — ele só pode ser excluído.';

  @override
  String get desktopRoomOwnerLeaveTransfer => 'Passar e sair';

  @override
  String get desktopComposerSendHintShift => 'Enviar · Shift+Enter\nBotão direito para enviar depois';

  @override
  String get desktopWallpaperUseDefault => 'Como nas configurações';

  @override
  String get desktopWallpaperClassic => 'Clássico';

  @override
  String get desktopWallpaperStandard => 'Padrão';

  @override
  String desktopWallpaperProfilePhoto(int n) {
    return 'Foto $n';
  }

  @override
  String get desktopChatWallpaperTitle => 'Papel de parede da conversa';

  @override
  String get desktopChatWallpaperMenu => 'Papel de parede da conversa…';

  @override
  String get desktopChatWallpaperSaved => 'Papel de parede salvo para esta conversa';

  @override
  String get desktopWallpaperPremiumOnly => 'Este papel de parede é do Premium — a assinatura é feita no app do celular';

  @override
  String get desktopGeneralStartMinimized => 'Iniciar minimizado';

  @override
  String get desktopGeneralStartMinimizedHint => 'Ao entrar no sistema, a janela não abre — o Secretly fica na bandeja';

  @override
  String get desktopGeneralCloseToTray => 'Fechar para a bandeja';

  @override
  String get desktopGeneralCloseToTrayOn => 'O X esconde a janela — mensagens e chamadas continuam chegando';

  @override
  String get desktopGeneralCloseToTrayOff => 'O X fecha o Secretly — nada chega até você abrir de novo';

  @override
  String get desktopGeneralLaunchNeedsApprovalWindows => 'A inicialização está desativada no Gerenciador de Tarefas → Aplicativos de inicialização — ative o Secretly lá';

  @override
  String get desktopSupportAttachLog => 'Anexar registro';

  @override
  String get desktopSupportLogEmpty => 'O registro ainda está vazio';

  @override
  String get desktopDevicesAddComputerTitle => 'Outro computador';

  @override
  String get desktopDevicesAddComputerHint => 'Computadores são conectados pelo celular. Instale o Secretly no outro computador e escolha lá “Entrar com o celular”; depois, no celular, abra Configurações → Dispositivos → “Conectar dispositivo” e escaneie o QR code que esse computador mostra.';

  @override
  String get desktopSettingsSignOutBodyOnlyDevice => 'Este computador é o único dispositivo com esta conta. Depois de sair, a conta só pode ser recuperada com o kit de recuperação — sem ele ninguém consegue restaurá-la, nem nós. Confirme antes que o kit está salvo.';

  @override
  String get desktopSettingsSignOutBodyUnknown => 'Deste computador serão removidas as conversas, as chaves e o cache. Se a conta também estiver em outro dispositivo, ela continua lá. Se este computador for o único dispositivo dela, a conta só poderá ser recuperada com o kit de recuperação.';

  @override
  String desktopPairingRetryIn(Object seconds) {
    return 'Nova tentativa em $seconds s';
  }

  @override
  String get desktopKitReadyTitle => 'Seu kit de recuperação está pronto';

  @override
  String get desktopKitReadyBody => 'Guarde-o fora deste computador — em um pen drive, em um gerenciador de senhas ou no papel. O kit junto com a senha abre a conta, então guarde-os separadamente.';

  @override
  String get desktopKitSaveToFile => 'Salvar em arquivo…';

  @override
  String get desktopKitSaveDialogTitle => 'Salvar o kit de recuperação';

  @override
  String desktopKitSavedTo(Object path) {
    return 'Salvo no arquivo: $path';
  }

  @override
  String desktopKitSaveFailed(Object error) {
    return 'Não foi possível salvar o arquivo: $error';
  }

  @override
  String get desktopKitShowQr => 'Mostrar o QR code e o texto';

  @override
  String get desktopKitSavedElsewhere => 'Salvo de outra forma';

  @override
  String get desktopKitConfirmTitle => 'O kit está mesmo salvo?';

  @override
  String get desktopKitConfirmBody => 'Confirme apenas se você copiou o texto do kit ou fotografou o QR code e o guardou em um lugar seguro fora deste computador. Sem o kit a conta não pode ser restaurada.';

  @override
  String get desktopKitConfirmYes => 'Sim, está salvo';

  @override
  String get desktopAuthKitConfirmed => 'Você confirmou que o kit está guardado em um lugar seguro. Com ele a conta pode ser recuperada.';

  @override
  String get desktopAboutSourceCode => 'Código-fonte';

  @override
  String desktopAboutLicenseLine(Object url) {
    return 'Licença: GNU AGPL-3.0. Código-fonte: $url';
  }

  @override
  String get desktopProfileLinkTitle => 'Abrir esta conversa?';

  @override
  String desktopProfileLinkBody(String name, String id) {
    return 'O link leva a uma conversa. Contato: $name ($id).';
  }

  @override
  String desktopProfileLinkBodyUnknown(String id) {
    return 'O link leva a uma conversa com o perfil $id.';
  }

  @override
  String get desktopProfileLinkOpen => 'Abrir conversa';

  @override
  String desktopUpdateAttemptFailed(String reason) {
    return 'A atualização não foi instalada: $reason';
  }

  @override
  String get desktopUpdateFailureDownload => 'não foi possível baixar o arquivo';

  @override
  String get desktopUpdateFailureVerification => 'o arquivo baixado não passou na verificação e foi excluído sem ser executado';

  @override
  String get desktopUpdateFailureLaunch => 'o instalador não iniciou';

  @override
  String get desktopUpdateFailureNotInstalled => 'depois do instalador, a versão anterior continua em execução';

  @override
  String get desktopUpdateRetry => 'Tentar novamente';

  @override
  String get desktopRestoreTakeOverTitle => 'Este computador passará a ser o dispositivo que fez o backup';

  @override
  String get desktopRestoreTakeOverBody => 'O backup foi feito por outro dispositivo — por exemplo, o seu celular. Depois da restauração, este computador ocupa o lugar dele. Se esse dispositivo ainda estiver em uso, as mensagens chegarão só a um dos dois, e o outro pode deixar de descriptografar as conversas ou perder a conexão com o servidor. Restaure assim só se esse dispositivo não existir mais. Para usar o computador junto com o celular, volte e vincule-o com um código QR.';

  @override
  String get desktopRestoreTakeOverConfirm => 'Restaurar mesmo assim';

  @override
  String get desktopServerBackupReplaceTitle => 'Substituir o backup no servidor?';

  @override
  String get desktopServerBackupReplaceBody => 'O servidor guarda um backup por conta. Um backup deste computador substitui o que foi feito pelo seu celular ou por outro dispositivo, e o anterior não poderá ser recuperado. Ele terá apenas o histórico que existe neste computador.';

  @override
  String get desktopServerBackupReplaceConfirm => 'Substituir';

  @override
  String get desktopBackupAutoPasswordMissing => 'a senha do backup não foi definida';

  @override
  String get desktopBackupAutoPasswordWeak => 'a senha do backup não atende mais aos requisitos';

  @override
  String get desktopBackupSetPassword => 'Definir a senha do backup';

  @override
  String get desktopSupportLogConfirmTitle => 'Anexar o registro?';

  @override
  String desktopSupportLogConfirmBody(String size) {
    return '$size de registros de serviço do app dos últimos dias. Veja o que ele contém antes de anexar: o registro vai para o suporte junto com a sua mensagem.';
  }

  @override
  String get desktopSupportLogView => 'Ver';

  @override
  String get desktopSupportLogAttachConfirm => 'Anexar';

  @override
  String get desktopSupportLogViewTitle => 'O que o registro contém';

  @override
  String get desktopDevicesEndNotConfirmed => 'o servidor não confirmou. Tente novamente mais tarde.';

  @override
  String get desktopPrivacyScreenCaptureTitle => 'Proteção contra capturas de tela';

  @override
  String get desktopPrivacyScreenCaptureSwitch => 'Ocultar as janelas do Secretly em capturas e gravações de tela';

  @override
  String get desktopPrivacyScreenCaptureHint => 'Capturas, gravações e compartilhamento de tela — incluindo o seu próprio compartilhamento em chamadas — não mostrarão o conteúdo das janelas do Secretly. Isso não impede que alguém fotografe a tela, e algumas ferramentas de captura ou versões do sistema podem não respeitar isso.';

  @override
  String get desktopPrivacyScreenCaptureFailed => 'O sistema não aceitou a proteção contra capturas de tela.';

  @override
  String get desktopSoundMessagesTitle => 'Som das mensagens';

  @override
  String get desktopSoundMessagesHint => 'Toca junto com as notificações de mensagens neste computador.';

  @override
  String get desktopSoundMutedNote => 'O som está desligado acima — o som escolhido não vai tocar.';

  @override
  String get desktopSoundInChatTitle => 'Som na conversa aberta';

  @override
  String get desktopSoundInChatSwitch => 'Novas mensagens na conversa aberta';

  @override
  String get desktopSoundInChatHint => 'Um som discreto em vez de uma notificação enquanto a conversa está aberta na janela ativa.';

  @override
  String get desktopSoundNameBubble => 'Bolha';

  @override
  String get desktopSoundNameBubbles => 'Bolhas';

  @override
  String get desktopSoundNameDrip => 'Gotejar';

  @override
  String get desktopSoundNamePing => 'Ping';

  @override
  String get desktopSoundNameSplash => 'Respingo';

  @override
  String get desktopSoundNameDrop => 'Gota';

  @override
  String get desktopSoundNameTone => 'Tom';

  @override
  String get desktopSoundNameKey => 'Tecla';

  @override
  String get desktopSoundNameClick => 'Clique';

  @override
  String get desktopSoundNameSwitch => 'Interruptor';

  @override
  String get desktopSoundNameMelody => 'Melodia';

  @override
  String get desktopSoundNamePulse => 'Pulso';

  @override
  String get desktopSoundNameDefault => 'Padrão';

  @override
  String get roomCallE2eeOn => 'Criptografia de ponta a ponta';

  @override
  String get roomCallE2eeOnHint => 'Só os participantes podem ouvir e ver esta chamada — nosso servidor não.';

  @override
  String get roomCallE2eeConnecting => 'Configurando a criptografia…';

  @override
  String get roomCallE2eeFailed => 'Não foi possível ativar a criptografia. Este dispositivo não pode entrar na chamada.';

  @override
  String get roomCallE2eeUnsupported => 'Chamadas em grupo criptografadas ainda não estão disponíveis neste dispositivo.';

  @override
  String get roomCallE2eeWaitingKey => 'Aguardando a chave';

  @override
  String get roomCallE2eeFailing => 'Não é possível descriptografar — talvez uma versão antiga';

  @override
  String roomCallE2eeUnknownParticipants(int count) {
    return 'Participantes desconhecidos sem áudio: $count';
  }

  @override
  String get roomCallOpenBanner => 'Sem criptografia de ponta a ponta — nosso servidor pode ver e ouvir esta chamada';

  @override
  String get roomCallJoinOpenTitle => 'Entrar em uma chamada sem criptografia?';

  @override
  String get roomCallJoinOpenBody => 'Esta chamada não tem criptografia de ponta a ponta: foi iniciada em uma versão antiga do Secretly. Nosso servidor pode vê-la e ouvi-la.';

  @override
  String get roomCallJoinOpenAction => 'Entrar mesmo assim';

  @override
  String get roomCallStartChoiceTitle => 'Iniciar uma chamada criptografada?';

  @override
  String roomCallStartChoiceBody(String names) {
    return 'Versão antiga do Secretly — não vão conseguir entrar: $names.';
  }

  @override
  String get roomCallStartChoiceNotify => 'Avisar no chat para atualizarem';

  @override
  String get roomCallStartEncrypted => 'Iniciar criptografada';

  @override
  String get roomCallStartOpen => 'Iniciar sem criptografia';

  @override
  String get roomCallUpdateNotice => 'Há uma chamada criptografada em andamento. Atualize o Secretly para entrar.';

  @override
  String get roomCallE2eeScreenShareIos => 'O compartilhamento de tela do iPhone ainda não está disponível em chamadas criptografadas';

  @override
  String get roomCallFull => 'A chamada criptografada está cheia';

  @override
  String get roomPrivateTopicNew => 'Novo tópico';

  @override
  String get roomPrivateTopicOpen => 'Aberto';

  @override
  String get roomPrivateTopicOpenHint => 'Todos na sala veem';

  @override
  String get roomPrivateTopicClosed => 'Privado';

  @override
  String get roomPrivateTopicClosedHint => 'Só convidados. Os outros não saberão que existe';

  @override
  String get roomPrivateTopicTitleHint => 'Nome do tópico';

  @override
  String get roomPrivateTopicMembers => 'Quem convidar';

  @override
  String get roomPrivateTopicOnlyYou => 'Só você por enquanto — dá para adicionar pessoas depois';

  @override
  String get roomPrivateTopicCreate => 'Criar';

  @override
  String get roomPrivateTopicFailed => 'Não foi possível criar o tópico privado';

  @override
  String roomPrivateTopicLimit(int count) {
    return 'Limite de tópicos privados atingido: $count';
  }

  @override
  String get roomPrivateTopicLabel => 'Tópico privado';

  @override
  String roomPrivateTopicInRoom(String room) {
    return 'Tópico privado · $room';
  }

  @override
  String get roomPrivateTopicAllowMembers => 'Criar tópicos privados';

  @override
  String get spaceGateEnterCode => 'Digite seu código';

  @override
  String get spaceGateWrongCode => 'O código não corresponde. Tente novamente.';

  @override
  String spaceGateWaitSeconds(int seconds) {
    return 'Aguarde $seconds s';
  }

  @override
  String get spaceGateUnlock => 'Desbloquear';

  @override
  String get spaceGateUseBiometrics => 'Usar biometria';

  @override
  String get spaceGateBiometricReason => 'Desbloqueie o Secretly';

  @override
  String get duressSetupTitle => 'Código de coação';

  @override
  String get duressSetupDescription => 'Este código abre um perfil separado e vazio no lugar do seu. Ele precisa ser diferente do seu código real. Quem vir você digitá-lo vê um mensageiro recém-instalado.';

  @override
  String get duressSectionTitle => 'Código de coação';

  @override
  String get duressSectionSubtitleSet => 'Configurado. Um segundo código abre um perfil separado e vazio.';

  @override
  String get duressSectionSubtitleUnset => 'Um segundo código que abre um perfil separado e vazio em vez do seu.';

  @override
  String get duressSectionChange => 'Alterar';

  @override
  String get duressSectionSetUp => 'Configurar';

  @override
  String get duressWipeMainTitle => 'Apagar o perfil principal quando o código for digitado';

  @override
  String get duressWipeMainSubtitle => 'Irreversível. A recuperação só é possível a partir de um Recovery Kit ou de um backup.';

  @override
  String get duressRemoveCode => 'Remover o código de coação';

  @override
  String duressWipeAfterAttemptsTitle(int attempts) {
    return 'Apagar tudo após $attempts tentativas malsucedidas';
  }

  @override
  String get duressWipeAfterAttemptsSubtitle => 'Ambos os perfis e o próprio bloqueio. Após 3 tentativas malsucedidas já se aplica um atraso.';

  @override
  String get duressSectionFootnote => 'Protege em uma inspeção do tipo \"me mostre seu celular\", mas não em uma análise forense do dispositivo. A biometria sempre abre o perfil principal. Para voltar a ele a partir do perfil-isca, feche o app e digite seu código real.';

  @override
  String get duressSaveFailed => 'Não foi possível salvar.';

  @override
  String get netSettingsImportNoNewMessages => 'Não há mensagens novas para este dispositivo.';

  @override
  String netSettingsImportReceived(int count) {
    return 'Mensagens recebidas: $count';
  }

  @override
  String get netSettingsImportNotEnvelopeFile => 'Este não é um arquivo de mensagens do Secretly ou foi alterado.';

  @override
  String get netSettingsImportCouldNotOpen => 'Não foi possível abrir o arquivo.';

  @override
  String get netSettingsImportCouldNotRead => 'Não foi possível ler o arquivo. Abra-o no Secretly: Configurações → Sem internet → \"Abrir um arquivo de mensagens\".';

  @override
  String get netSettingsPathDirect => 'Direto';

  @override
  String get netSettingsPathFallback => 'Por endereço alternativo';

  @override
  String get netSettingsPathMirror => 'Através de um espelho';

  @override
  String get netSettingsPathCdn => 'Através de CDN';

  @override
  String get netSettingsPathProxy => 'Através de proxy';

  @override
  String get netSettingsPathSocks => 'Através de SOCKS';

  @override
  String get netSettingsPathTor => 'Através de Tor';

  @override
  String get netSettingsProxyHostError => 'Digite um nome de servidor, por exemplo proxy.example.org';

  @override
  String get netSettingsSocksAddressError => 'Digite um endereço como 127.0.0.1:9050';

  @override
  String get netSettingsNoContactsYet => 'Ainda não há contatos.';

  @override
  String get netSettingsPickRecipientTitle => 'Para quem é o arquivo';

  @override
  String get netSettingsNothingToCarry => 'Não há nada para levar a este contato da última semana.';

  @override
  String get netSettingsCouldNotCreateFile => 'Não foi possível criar o arquivo.';

  @override
  String get netSettingsTitle => 'Rede';

  @override
  String get netSettingsPathToServersTitle => 'Caminho para os servidores';

  @override
  String get netSettingsPathDirectOff => 'Direto. Os caminhos alternativos estão desativados ou indisponíveis.';

  @override
  String get netSettingsTryAlternativeTitle => 'Procurar caminhos alternativos';

  @override
  String get netSettingsTryAlternativeSubtitle => 'Quando o caminho direto está bloqueado, o app tenta por conta própria endereços alternativos, espelhos e proxies. O conteúdo continua criptografado de ponta a ponta.';

  @override
  String get netSettingsVolunteerProxyTitle => 'Proxy de voluntário';

  @override
  String get netSettingsVolunteerProxyDescription => 'Um link como secretly://proxy#host. O proprietário do proxy não consegue ler seu tráfego, mas vê que você usa o Secretly.';

  @override
  String get netSettingsSocksTitle => 'SOCKS5 (por exemplo, Tor através do Orbot)';

  @override
  String get netSettingsSendWithoutNetworkTitle => 'Enviar sem rede';

  @override
  String get netSettingsSendWithoutNetworkSubtitle => 'Um arquivo com suas mensagens criptografadas para um contato, da última semana. Entregue-o como quiser — pendrive, Bluetooth, outro mensageiro.';

  @override
  String get netSettingsOpenMessageFileTitle => 'Abrir um arquivo de mensagens';

  @override
  String get netSettingsOpenMessageFileSubtitle => 'Um arquivo .secretly de um contato. As mensagens para outros dispositivos e as que você já tem são ignoradas.';

  @override
  String get netSettingsDeliveryReportsTitle => 'Relatórios de entrega anônimos';

  @override
  String get netSettingsDeliveryReportsSubtitle => 'Uma vez por dia: plataforma, tipo de rede, qual caminho funcionou e quais falharam, país pelo idioma do sistema. Sem identificadores nem endereços.';

  @override
  String get netSettingsOrbotTitle => 'Pelo Orbot (Tor)';

  @override
  String get netSettingsOrbotSubtitle => 'Preenche o endereço SOCKS do Orbot: 127.0.0.1:9050. Instale o Orbot e inicie-o; o Secretly não consegue verificar se ele está funcionando.';

  @override
  String get netSettingsOrbotDone => 'Endereço SOCKS definido para o Orbot. Inicie o Orbot e volte aqui.';

  @override
  String get netSettingsTorTitle => 'Tor como último recurso';

  @override
  String get netSettingsTorSubtitle => 'Mais lento e gasta mais bateria; só é usado quando todo o resto está bloqueado.';

  @override
  String get socialRecoveryGuardiansTitle => 'Guardiões';

  @override
  String get socialRecoveryEntryGuardiansSubtitle => 'Amigos que, juntos, podem recuperar seu perfil se o celular for perdido. Sozinho, nenhum deles consegue fazer nada.';

  @override
  String get socialRecoveryHelpSomeoneTitle => 'Ajudar alguém a recuperar';

  @override
  String get socialRecoveryHelpSomeoneSubtitle => 'Se você for guardião de alguém.';

  @override
  String get socialRecoveryRecoverMineTitle => 'Recuperar meu perfil';

  @override
  String get socialRecoveryRecoverMineSubtitle => 'Em um celular novo, com a ajuda dos seus guardiões.';

  @override
  String get socialRecoveryNeedTwoGuardians => 'Escolha pelo menos dois guardiões.';

  @override
  String get socialRecoverySendSharesFailed => 'Não foi possível enviar as partes. Verifique sua conexão.';

  @override
  String get socialRecoveryOwnerIntro => 'Seu perfil é dividido em partes entre os guardiões. Para recuperá-lo você precisa de tantos deles quantos escolher. Escolha pessoas cuja voz você reconhece e com quem conferiu o código de segurança.';

  @override
  String get socialRecoveryIsSetUp => 'A recuperação está configurada';

  @override
  String get socialRecoveryWaitingConfirmations => 'Aguardando confirmações';

  @override
  String socialRecoveryConfirmedProgress(int accepted, int total, int threshold) {
    return '$accepted de $total confirmaram. São necessários $threshold para recuperar.';
  }

  @override
  String get socialRecoveryGuardianHoldsPart => 'Guarda uma parte';

  @override
  String get socialRecoveryGuardianNotSent => 'Não enviado';

  @override
  String get socialRecoveryGuardianSentWaiting => 'Enviado, aguardando';

  @override
  String socialRecoveryPickContacts(int max) {
    return 'Escolha de 2 a $max contatos';
  }

  @override
  String get socialRecoveryNoContactsYet => 'Ainda não há contatos.';

  @override
  String socialRecoveryThresholdLabel(int threshold, int total) {
    return 'Guardiões necessários para recuperar: $threshold de $total';
  }

  @override
  String get socialRecoveryThresholdWarning => 'Esse número de guardiões, agindo em conjunto, poderia recuperar seu perfil sem você. Evite pessoas próximas demais entre si.';

  @override
  String get socialRecoverySendParts => 'Enviar as partes';

  @override
  String get socialRecoveryUpdateGuardians => 'Atualizar guardiões';

  @override
  String get socialRecoveryTurnOff => 'Desativar a recuperação';

  @override
  String get socialRecoveryCodeScanTitle => 'Código de recuperação';

  @override
  String get socialRecoveryNotRecoveryCode => 'Este não é um código de recuperação.';

  @override
  String get socialRecoveryNoCodeInClipboard => 'Não há nenhum código de recuperação na área de transferência.';

  @override
  String get socialRecoverySendFailed => 'Não foi possível enviar. Verifique sua conexão.';

  @override
  String get socialRecoveryHelpRecoverTitle => 'Ajudar a recuperar';

  @override
  String get socialRecoveryNotGuardianYet => 'Você ainda não é guardião de ninguém. Quando alguém escolher você, o nome dessa pessoa aparece aqui.';

  @override
  String get socialRecoveryWhoAreYouHelping => 'A quem você está ajudando';

  @override
  String socialRecoveryThresholdOfGuardians(int threshold, int guardians) {
    return 'São necessários $threshold de $guardians guardiões';
  }

  @override
  String get socialRecoveryScanCode => 'Escanear código';

  @override
  String get socialRecoveryPasteCode => 'Colar código';

  @override
  String get socialRecoveryCheckWordsByVoice => 'Confira as palavras por voz';

  @override
  String get socialRecoveryCheckWordsExplanation => 'Ligue para a pessoa ou encontre-se com ela. Peça que leia as palavras da tela dela. Se alguma palavra não coincidir, ou se você não tiver certeza de que é ela, não envie. É assim que um invasor tomaria o perfil de outra pessoa.';

  @override
  String get socialRecoveryHeardWordsConfirm => 'Ouvi estas palavras desta pessoa';

  @override
  String get socialRecoverySent => 'Enviado';

  @override
  String get socialRecoverySendMyPart => 'Enviar minha parte';

  @override
  String get socialRecoveryRecoverProfileTitle => 'Recuperar perfil';

  @override
  String get socialRecoveryRecoverIntro => 'Este celular vai substituir o perfil agora aberto pelo seu perfil anterior. Seus guardiões enviam as partes deles e, assim que forem suficientes, o app reinicia já com seu perfil.';

  @override
  String get socialRecoveryShowCodeToGuardians => 'Mostrar o código aos guardiões';

  @override
  String get socialRecoveryShowCodeHint => 'Mostre o código a um guardião ou envie por escrito e depois leia estas palavras para ele em voz alta.';

  @override
  String get socialRecoveryCopyCode => 'Copiar código';

  @override
  String get socialRecoveryWaitingGuardians => 'Aguardando os guardiões';

  @override
  String socialRecoveryReceivedProgress(int received, int threshold) {
    return 'Recebidas $received de $threshold';
  }

  @override
  String get socialRecoveryPartDidNotFit => 'Uma das partes não encaixou. Peça a outro guardião.';

  @override
  String socialRecoveryAssembleFailed(String error) {
    return 'Não foi possível reconstruir o perfil ($error).';
  }

  @override
  String get socialRecoveryCancel => 'Cancelar';

  @override
  String get disappearingTitle => 'Mensagens temporárias';

  @override
  String disappearingSubtitleOn(Object duration) {
    return '$duration · para todos na conversa';
  }

  @override
  String get disappearingDialogHint => 'As mensagens são apagadas dos dispositivos de todos os participantes quando o tempo acaba. Isso não protege contra capturas de tela nem contra dispositivos com uma versão antiga do app.';

  @override
  String get disappearingCustom => 'Personalizado…';

  @override
  String get disappearingCustomTitle => 'Tempo personalizado';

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
  String get disappearingUnitDays => 'dias';

  @override
  String get disappearingCustomInvalid => 'Digite um número dentro do intervalo permitido';

  @override
  String disappearingBannerOn(Object duration) {
    return 'Mensagens temporárias: $duration';
  }

  @override
  String get disappearingPeerOutdated => 'Seu contato tem uma versão antiga do app — do lado dele as mensagens não vão desaparecer.';

  @override
  String get disappearingOwnOutdated => 'Um dos seus dispositivos tem uma versão antiga do app — lá as mensagens não vão desaparecer.';

  @override
  String get disappearingSupportUnknown => 'Não foi possível verificar a versão do app do seu contato.';

  @override
  String get disappearingChipTooltip => 'Mensagens temporárias — para todos na conversa';

  @override
  String get disappearingUpdated => 'O temporizador das mensagens temporárias foi alterado';

  @override
  String get disappearingSetFailed => 'Não foi possível alterar o temporizador';

  @override
  String get disappearingAdminOnly => 'Só o proprietário e os administradores podem alterar o temporizador';

  @override
  String get disappearingRoomOutdated => 'Alguns membros têm uma versão antiga do app — para eles as mensagens não vão desaparecer.';

  @override
  String get disappearingQuoteGone => 'A mensagem desapareceu';

  @override
  String get serverAuthAlertTitle => 'A resposta do servidor não passou na verificação';

  @override
  String get serverAuthAlertBody => 'Alguém entre você e o servidor do Secretly pode estar alterando os dados. Suas conversas existentes continuam protegidas e funcionando. Novos contatos e dispositivos não serão aceitos até que isso passe. Tente outra rede ou um proxy.';

  @override
  String get serverAuthAlertDismiss => 'Entendi';

  @override
  String get stickerPackAccessTitle => 'Quem pode adicionar este pacote';

  @override
  String get stickerPackAccessOpen => 'Aberto';

  @override
  String get stickerPackAccessOpenHint => 'Quem receber uma figurinha sua poderá adicionar o pacote inteiro. Ele nunca vai para o servidor.';

  @override
  String get stickerPackAccessClosed => 'Fechado';

  @override
  String get stickerPackAccessClosedHint => 'Só você terá o pacote. Verão as figurinhas que você enviar, mas não poderão adicionar o pacote. As figurinhas enviadas ficam no aparelho deles — isso não impede capturas de tela.';

  @override
  String get stickerPackClosedExistingNote => 'Quem já adicionou o pacote continua com ele.';

  @override
  String get stickerPackClosedLabel => 'Pacote fechado';

  @override
  String get stickerPackClosedNote => 'O autor não permite adicionar este pacote';

  @override
  String get stickerCreateFromPhoto => 'De uma foto';

  @override
  String get stickerCreateTextOnly => 'Figurinha de texto';

  @override
  String stickerCreateFailed(String error) {
    return 'Não foi possível criar a figurinha: $error';
  }

  @override
  String stickerPackMissingNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam transferir $count figurinhas — o autor pode estar usando uma versão antiga do app',
      one: 'Falta transferir $count figurinha — o autor pode estar usando uma versão antiga do app',
    );
    return '$_temp0';
  }

  @override
  String get stickerAddedToPack => 'Figurinha adicionada ao pacote';

  @override
  String stickerSaveFailed(String error) {
    return 'Não foi possível salvar: $error';
  }

  @override
  String get stickerFavoritesPackTitle => 'Favoritos';

  @override
  String get stickerAddedToFavorites => 'Figurinha adicionada aos favoritos';

  @override
  String get stickerAnimationUnavailable => 'A animação não está disponível neste aparelho';

  @override
  String get stickerMotionPickTitle => 'Escolha um efeito de movimento';

  @override
  String get stickerMotionSlow => 'Lento';

  @override
  String get stickerMotionNormal => 'Normal';

  @override
  String get stickerMotionFast => 'Rápido';

  @override
  String get stickerMotionPulse => 'Pulso';

  @override
  String get stickerMotionBounce => 'Pulo';

  @override
  String get stickerMotionWobble => 'Balanço';

  @override
  String get stickerMotionTada => 'Ta-da';

  @override
  String get stickerReadyTitle => 'Sua figurinha';

  @override
  String get stickerPickEmojiHint => 'Escolha os emojis que combinam com a figurinha';

  @override
  String get stickerSend => 'Enviar figurinha';

  @override
  String get stickerAnimating => 'Animando…';

  @override
  String get stickerChangeMotion => 'Mudar movimento';

  @override
  String get stickerAnimatePremium => 'Animar · Premium';

  @override
  String get stickerMakeFavorite => 'Adicionar aos favoritos';

  @override
  String get stickerAddToPack => 'Adicionar ao pacote';

  @override
  String get stickerBack => 'Voltar';

  @override
  String get stickerNewPack => 'Novo pacote';

  @override
  String get stickerNewPackHint => 'Dê um nome ao pacote.';

  @override
  String get stickerCreate => 'Criar';

  @override
  String get stickerEditorObjectNotFound => 'Nenhum objeto reconhecido';

  @override
  String get stickerEditorPickObject => 'Selecione um objeto';

  @override
  String get stickerEditorText => 'Texto';

  @override
  String get stickerEditorSelectObject => 'Selecione o objeto';

  @override
  String get stickerWord => 'Figurinha';

  @override
  String get stickerEditorUndo => 'Desfazer';

  @override
  String get stickerEditorRedo => 'Refazer';

  @override
  String get stickerEditorDelete => 'Excluir';

  @override
  String get stickerEditorDone => 'Concluído';

  @override
  String get stickerEditorBgNone => 'Sem fundo';

  @override
  String get stickerEditorBgSolid => 'Preenchimento';

  @override
  String get stickerEditorBgPill => 'Etiqueta';

  @override
  String get stickerEditorOutline => 'Contorno';

  @override
  String get stickerEditorBackground => 'Fundo';

  @override
  String get stickerEditorRecut => 'Recortar de novo';

  @override
  String get stickerEditorCut => 'Recortar objeto';

  @override
  String get stickerEditorDraw => 'Desenho';

  @override
  String get stickerEditorAdjust => 'Ajustes';

  @override
  String get stickerEditorEmoji => 'Emoji';

  @override
  String get stickerEditorExposure => 'Exposição';

  @override
  String get stickerEditorContrast => 'Contraste';

  @override
  String get stickerEditorSaturation => 'Saturação';

  @override
  String get stickerEditorTapObjects => 'Toque nos objetos que quer manter';

  @override
  String get stickerEditorObjectSelected => 'Objeto selecionado';

  @override
  String stickerPackInstallFailed(String error) {
    return 'Não foi possível instalar o pacote de figurinhas: $error';
  }

  @override
  String stickerPackRemoveFailed(String error) {
    return 'Não foi possível remover o pacote de figurinhas: $error';
  }

  @override
  String get stickerPackRemoveTitle => 'Remover pacote de figurinhas?';

  @override
  String stickerPackRemoveBody(String title) {
    return 'O pacote \"$title\" ficará no catálogo, mas os arquivos locais serão removidos.';
  }

  @override
  String get stickerPackRemoveAction => 'Remover';

  @override
  String stickerPackRemovedSnack(String title) {
    return '\"$title\" removido deste aparelho.';
  }

  @override
  String get stickerPackEdit => 'editar';

  @override
  String get stickerPackCoverUpdated => 'Capa do pacote atualizada';

  @override
  String stickerPackFull(int max) {
    return 'Este pacote já tem $max figurinhas — crie um novo';
  }

  @override
  String get settingsGroupProfile => 'Perfil';

  @override
  String get settingsGroupRecovery => 'Recuperação';

  @override
  String get settingsCaptionAccountRestore => 'O ID e o backup servem para recuperar sua conta em um celular novo. Anote o ID e guarde-o longe do celular.';

  @override
  String get settingsGroupLeave => 'Sair e excluir';

  @override
  String get settingsCaptionLeave => 'Sair apaga os dados só neste dispositivo. Excluir apaga também o perfil no servidor e não pode ser desfeito.';

  @override
  String get settingsGroupGeneral => 'Geral';

  @override
  String get settingsGroupMessages => 'Mensagens';

  @override
  String get settingsCaptionMessages => 'Qualquer pessoa com seu celular na mão pode ver o texto e o nome na notificação.';

  @override
  String get settingsGroupCalls => 'Chamadas';

  @override
  String get settingsGroupInApp => 'Dentro do app';

  @override
  String get settingsCaptionInApp => 'Sons e vibração enquanto o Secretly está aberto.';

  @override
  String get settingsGroupNotificationLook => 'Aparência das notificações';

  @override
  String get settingsGroupBackground => 'Em segundo plano';

  @override
  String get settingsGroupQr => 'Código QR';

  @override
  String get settingsGroupPersonal => 'Pessoal';

  @override
  String get settingsGroupWhoCan => 'Quem pode ver e entrar em contato';

  @override
  String get settingsGroupNewChats => 'Novas conversas';

  @override
  String get settingsGroupSearchBlocking => 'Busca e bloqueios';

  @override
  String get settingsGroupPhoneContacts => 'Contatos do celular';

  @override
  String get settingsGroupInactive => 'Se eu ficar muito tempo ausente';

  @override
  String get settingsCaptionInactive => 'Se você não abrir o Secretly durante esse tempo, a conta é excluída automaticamente.';

  @override
  String get settingsGroupAppLanguage => 'Idioma do app';

  @override
  String get settingsGroupTranslation => 'Tradução';

  @override
  String get settingsGroupStatus => 'Status';

  @override
  String get settingsGroupBlocked => 'Se o Secretly estiver bloqueado';

  @override
  String get settingsCaptionBlocked => 'Normalmente não é preciso configurar nada. O proxy e o Orbot são para quando os caminhos alternativos não ajudam.';

  @override
  String get settingsGroupOwnProxy => 'Proxy próprio';

  @override
  String get settingsGroupOffline => 'Sem internet';

  @override
  String get settingsCaptionOffline => 'É um arquivo, não uma conexão ao vivo: o contato lê as mensagens quando abrir o arquivo.';

  @override
  String get settingsGroupHelpDelivery => 'Ajudar a melhorar a entrega';

  @override
  String get netHowItWorksTitle => 'Como funciona';

  @override
  String get netHowItWorksSubtitle => 'Em palavras simples: contornar bloqueios e enviar sem internet';

  @override
  String get netHowStep1Title => 'Como uma mensagem chega';

  @override
  String get netHowStep1Body => 'O celular criptografa a mensagem antes de enviar. O servidor a guarda criptografada enquanto o contato está offline e entrega quando ele voltar. O servidor não consegue lê-la.';

  @override
  String get netHowStep2Title => 'Se o Secretly estiver bloqueado';

  @override
  String get netHowStep2Body => '“Procurar caminhos alternativos” já vem ligado. O app testa sozinho um endereço reserva, uma cópia do servidor (“espelho”) e grandes redes de entrega (“CDN”), difíceis de bloquear por inteiro. A primeira conexão pode demorar mais.';

  @override
  String get netHowStep3Title => 'Se isso não ajudou';

  @override
  String get netHowStep3Body => 'Peça a alguém de confiança um link de proxy e cole em “Proxy de voluntário”. Você também pode instalar o Orbot, o app da rede Tor. É mais lento e o Orbot gasta bateria.';

  @override
  String get netHowStep4Title => 'Sem internet nenhuma';

  @override
  String get netHowStep4Body => 'Toque em “Enviar sem rede”, escolha o contato e passe o arquivo como quiser: pendrive, AirDrop, Bluetooth. Ele abre no Secretly. O arquivo leva só mensagens já escritas na última semana. Ainda não há conexão ao vivo por Bluetooth nem por celulares próximos.';

  @override
  String get netHowStep5Title => 'Chamadas';

  @override
  String get netHowStep5Body => 'Em “Privacidade” você pode ocultar seu endereço nas chamadas: a chamada passa pelo nosso servidor e o contato não vê seu endereço IP. O atraso pode aumentar um pouco.';

  @override
  String get netHowStep6Title => 'Para as mensagens não chegarem atrasadas';

  @override
  String get netHowStep6Body => 'O sistema do celular pode “adormecer” o Secretly e então as mensagens só chegam quando você abrir o app. Em “Confiabilidade” você vê o que atrapalha a entrega.';

  @override
  String get settingsHelpGotIt => 'Entendi';

  @override
  String get settingsHelpTip => 'Dica';

  @override
  String get settingsHelpButton => 'Explicação';

  @override
  String get settingsHubAccountGroup => 'Conta e proteção';

  @override
  String get settingsHubTalkGroup => 'Comunicação';

  @override
  String get settingsHubConnectionGroup => 'Conexão';

  @override
  String get settingsHubPhoneGroup => 'Celular';

  @override
  String get settingsHubMoreGroup => 'Mais';

  @override
  String get settingsHubAccountSub => 'Nome, Secretly ID, QR, backup';

  @override
  String get settingsHubPrivacySub => 'Quem vê você e pode te escrever';

  @override
  String get settingsHubSecuritySub => 'Bloqueio do app, conversas pessoais';

  @override
  String get settingsHubDevicesSub => 'Onde sua conta está aberta';

  @override
  String get settingsHubNotificationsSub => 'Mensagens, salas, chamadas';

  @override
  String get settingsHubChatsSub => 'Tema, fundos, balões, ícone';

  @override
  String get settingsHubLanguageSub => 'Idioma do app e tradução';

  @override
  String get settingsHubNetworkSub => 'Como o Secretly chega aos servidores';

  @override
  String get settingsHubOfflineSub => 'Passar mensagens em um arquivo';

  @override
  String get settingsHubReliabilitySub => 'O que pode atrasar a entrega';

  @override
  String get settingsHubSystemSub => 'Redefinir e mensagens do sistema';

  @override
  String get settingsHubInviteSub => 'Compartilhar um link';

  @override
  String get settingsHubDonateSub => 'Ajudar o projeto';

  @override
  String get settingsHubSupportSub => 'Fale com a gente';

  @override
  String get settingsHubPolicySub => 'O que é armazenado e onde';

  @override
  String get settingsHubAboutSub => 'Versão e licenças';

  @override
  String get settingsIntroAccount => 'Como os outros veem você e como não perder o acesso às conversas.';

  @override
  String get settingsIntroPrivacy => 'Decida quem vê seus dados e quem pode falar com você.';

  @override
  String get settingsIntroSecurity => 'Proteção caso o celular vá parar em outras mãos.';

  @override
  String get settingsIntroNotifications => 'O que avisar e como. Comece pela chave principal.';

  @override
  String get settingsIntroLanguage => 'O idioma em que o Secretly fala com você.';

  @override
  String get settingsIntroNetwork => 'Como o Secretly se conecta aos servidores. Normalmente não é preciso mudar nada.';

  @override
  String get settingsIntroOffline => 'Sem nenhuma internet, você pode passar as mensagens em um arquivo — num pen drive, por Bluetooth ou em outro app de mensagens.';

  @override
  String get settingsIntroReliability => 'Verificamos se o sistema impede que mensagens e chamadas cheguem na hora.';

  @override
  String get settingsIntroPower => 'Desligue os efeitos se o celular esquentar ou descarregar rápido.';

  @override
  String get settingsIntroStorage => 'Quanto espaço o Secretly ocupa no celular.';

  @override
  String get settingsIntroSystem => 'Ações de serviço. Use só se algo deu errado.';

  @override
  String get settingsGroupShare => 'Compartilhar';

  @override
  String get settingsGroupMedia => 'Mídia';

  @override
  String get settingsGroupData => 'Dados';

  @override
  String get settingsGroupLock => 'Bloqueio';

  @override
  String get settingsGroupManual => 'Configuração manual';

  @override
  String get settingsHelpManual => 'Só é necessária se os caminhos alternativos não ajudaram. Escolha uma opção: um proxy de um voluntário que você conhece, SOCKS5 ou Tor pelo Orbot.';

  @override
  String get settingsGroupConnection => 'Conexão';

  @override
  String get settingsGroupSend => 'Enviar';

  @override
  String get settingsGroupReceive => 'Receber';

  @override
  String get settingsOpenPersonalChats => 'Abrir conversas pessoais';

  @override
  String get settingsOpenPersonalChatsSub => 'Sua coleção oculta de conversas';

  @override
  String get offlineStep1Title => 'Crie um arquivo';

  @override
  String get offlineStep1Body => 'Escolha um contato — o arquivo leva suas mensagens criptografadas para essa pessoa da última semana.';

  @override
  String get offlineStep2Title => 'Passe como quiser';

  @override
  String get offlineStep2Body => 'Pen drive, Bluetooth, AirDrop, outro app de mensagens. Só o destinatário consegue ler as mensagens.';

  @override
  String get offlineStep3Title => 'O contato abre o arquivo';

  @override
  String get offlineStep3Body => 'No Secretly: “Sem internet” → “Abrir um arquivo de mensagens”. As mensagens aparecem na conversa.';

  @override
  String get translateSameLanguage => 'A mensagem já está neste idioma';

  @override
  String get translateUndetected => 'Não foi possível detectar o idioma. Escolha o idioma de origem em Configurações → Idioma.';

  @override
  String get translateUnsupported => 'O tradutor do celular ainda não conhece este idioma';

  @override
  String get translateDownloadFailed => 'Não foi possível baixar o pacote de idioma. Verifique a conexão e toque de novo.';

  @override
  String get translateFailed => 'Não foi possível traduzir. Toque de novo.';

  @override
  String get translateNothing => 'Não há nada para traduzir aqui';

  @override
  String get translateDownloading => 'Baixando o pacote de idioma — só é preciso uma vez';

  @override
  String get translateButtonTooltip => 'Traduzir';

  @override
  String get attachmentMetadataScrubFailed => 'Não foi possível remover a localização e os dados do celular deste arquivo, por isso ele não foi enviado. Tente outra foto ou envie como arquivo.';

  @override
  String get backupServerWrongPassword => 'Senha errada ou não há backup para este ID de perfil. Verifique o ID, o teclado e as maiúsculas.';

  @override
  String backupServerLocked(String time) {
    return 'Muitas senhas erradas nesta rede. Tente depois das $time ou em outra rede.';
  }

  @override
  String get backupServerSection => 'Backup no servidor';

  @override
  String get backupServerDelete => 'Excluir backup do servidor';

  @override
  String get backupServerDeleteFooter => 'O backup criptografado é removido do servidor. Os backups neste aparelho e em arquivos continuam.';

  @override
  String get backupServerDeleteConfirmTitle => 'Excluir o backup do servidor?';

  @override
  String get backupServerDeleteConfirmBody => 'Não será possível restaurar as conversas do servidor em um celular novo. O backup automático no servidor será desligado. Não dá para desfazer.';

  @override
  String get backupServerDeleteConfirm => 'Excluir';

  @override
  String get backupServerDeleteDone => 'Backup excluído do servidor';

  @override
  String get backupServerDeleteNone => 'Não havia backup no servidor';

  @override
  String get backupServerDeleteFailed => 'Não foi possível excluir o backup. Verifique a conexão e tente de novo.';

  @override
  String get backupAutoErrorNoPassword => 'O backup automático não está sendo criado: a senha do backup não foi definida. Defina-a — sem senha não dá para criptografar o backup.';

  @override
  String get backupAutoErrorWeakPassword => 'O backup automático não está sendo criado: a senha não atende mais aos requisitos. Defina uma nova.';

  @override
  String backupKeystoreUnreadable(String slot) {
    return 'Não foi possível ler a chave “$slot” do armazenamento protegido do celular, por isso o backup não foi criado. As conversas neste celular estão intactas. Fale com o suporte — dá para resolver sem perder dados.';
  }

  @override
  String get stickerDeleteTitle => 'Excluir a figurinha?';

  @override
  String stickerDeleteBody(String title) {
    return 'A figurinha será removida de “$title”. As já enviadas nas conversas continuam lá.';
  }

  @override
  String get stickerDeleteLastTitle => 'Excluir o pacote inteiro?';

  @override
  String stickerDeleteLastBody(String title) {
    return 'É a última figurinha de “$title”. Ao excluí-la, o pacote inteiro é excluído.';
  }

  @override
  String get stickerDeleteAction => 'Excluir';

  @override
  String get stickerPackSettings => 'Configurações do pacote';

  @override
  String get stickerMore => 'Mais';

  @override
  String get stickerPackRemoveFromMine => 'Remover dos meus pacotes';

  @override
  String stickerPackRemoveFromMineBody(String title) {
    return '“$title” vai sumir do seu painel. O autor e os outros continuam com ele; você pode adicioná-lo de novo tocando numa figurinha dele numa conversa.';
  }

  @override
  String get stickerPackDeleteWhole => 'Excluir pacote';

  @override
  String get stickerPackDeleteWholeTitle => 'Excluir o pacote?';

  @override
  String stickerPackDeleteWholeBody(String title) {
    return 'O pacote “$title” será excluído deste aparelho. As figurinhas já enviadas continuam nas conversas.';
  }

  @override
  String get stickerMakeCover => 'Usar como capa';

  @override
  String get stickerRemoveFromFavorites => 'Remover dos favoritos';

  @override
  String get stickerRemovedFromFavorites => 'Removida dos favoritos';

  @override
  String stickerAddToThisPack(String title) {
    return 'Adicionar a “$title”';
  }

  @override
  String get stickerAddSticker => 'Adicionar figurinha';

  @override
  String get welcomeTagline => 'Sem número nem e-mail. Sua conta é uma chave que vive só nos seus dispositivos.';

  @override
  String get welcomeCreateAccount => 'Criar conta';

  @override
  String get welcomeHaveAccount => 'Já tenho uma conta';

  @override
  String welcomeTermsNotice(String terms, String privacy) {
    return 'Ao continuar, você aceita os $terms e a $privacy';
  }

  @override
  String get welcomeTermsLink => 'termos';

  @override
  String get welcomePrivacyLink => 'política de privacidade';

  @override
  String get welcomeNameTitle => 'Qual é o seu nome?';

  @override
  String get welcomeNameBody => 'Seus contatos verão este nome. Dá para mudar depois.';

  @override
  String get welcomeNameHint => 'Nome ou apelido';

  @override
  String get welcomeKeysStepIdentity => 'Criando sua chave de identidade';

  @override
  String get welcomeKeysStepPrekeys => 'Preparando chaves para as primeiras mensagens';

  @override
  String get welcomeKeysStepStorage => 'Criptografando o armazenamento';

  @override
  String get welcomeKeysReady => 'Suas chaves estão prontas';

  @override
  String get welcomeKeysNote => 'As chaves são criadas neste aparelho — o servidor nunca as vê';

  @override
  String get welcomeBackupTitle => 'Backup';

  @override
  String get welcomeBackupBodyCloud => 'Suas conversas sobrevivem à perda do celular. O backup é criptografado com uma senha que só você sabe.';

  @override
  String get welcomeBackupBodyDevice => 'O backup fica neste aparelho. Passe-o para um novo junto com a senha.';

  @override
  String get welcomeBackupInCloud => 'Na nuvem';

  @override
  String get welcomeBackupOnDevice => 'No aparelho';

  @override
  String get welcomeBackupPasswordHint => 'Crie uma senha';

  @override
  String get welcomeBackupPasswordRepeatHint => 'Repita a senha';

  @override
  String get welcomePasswordShow => 'Mostrar';

  @override
  String get welcomePasswordHide => 'Ocultar';

  @override
  String get welcomePasswordStrong => 'Forte';

  @override
  String get welcomePasswordVeryStrong => 'Muito forte';

  @override
  String get welcomeBackupEnable => 'Ativar backup';

  @override
  String get welcomeBackupLater => 'Configurar depois';

  @override
  String get welcomeBackupOnTitle => 'Backup ativado';

  @override
  String welcomeBackupOnBody(String schedule) {
    return '$schedule. Dá para mudar nas Configurações.';
  }

  @override
  String get welcomeNotifyTitle => 'Não perca mensagens';

  @override
  String get welcomeNotifyBody => 'Apple e Google só repassam um sinal de que chegou algo novo — o texto nunca passa por eles.';

  @override
  String get welcomeNotifyPreviewMessage => 'Nova mensagem';

  @override
  String get welcomeNotifyPreviewCall => 'Chamada recebida';

  @override
  String get welcomeNotifyNow => 'agora';

  @override
  String get welcomeNotifyAllow => 'Permitir notificações';

  @override
  String get welcomeNotifyNotNow => 'Agora não';

  @override
  String welcomeDoneTitle(String name) {
    return 'Boas-vindas, $name';
  }

  @override
  String get welcomeDoneTitleNoName => 'Boas-vindas';

  @override
  String get welcomeDoneBody => 'Sua conta está pronta. Convide as pessoas com quem quer conversar.';

  @override
  String get welcomeDoneIdCaption => 'Seu Secretly ID — é por ele que te encontram e que você restaura a conta. Guarde-o.';

  @override
  String get welcomeCopy => 'Copiar';

  @override
  String get welcomeCopied => 'Copiado';

  @override
  String get welcomeOpenApp => 'Abrir o Secretly';

  @override
  String get welcomeRestoreTitle => 'Restauração';

  @override
  String get welcomeRestoreSubtitle => 'De onde recuperar a conta?';

  @override
  String get welcomeRestoreCloudTitle => 'Backup na nuvem';

  @override
  String get welcomeRestoreCloudBody => 'Você precisa do Secretly ID e da senha do backup';

  @override
  String get welcomeRestoreCloudFormBody => 'Digite seu Secretly ID e a senha do backup.';

  @override
  String get welcomeRestoreBackupPasswordHint => 'Senha do backup';

  @override
  String get welcomeRestoreFileTitle => 'Arquivo no aparelho';

  @override
  String get welcomeRestoreFileFormTitle => 'Arquivo de backup';

  @override
  String get welcomeRestoreFileFormBody => 'Escolha o backup e digite a senha dele.';

  @override
  String get welcomeRestoreFilePick => 'Procurar backup no aparelho';

  @override
  String get welcomeRestoreFileChosen => 'Arquivo escolhido';

  @override
  String get welcomeRestoreFileOther => 'Trocar';

  @override
  String get welcomeRestoreStepDownload => 'Baixando o backup';

  @override
  String get welcomeRestoreStepDecrypt => 'Verificando a senha e descriptografando';

  @override
  String get welcomeRestoreStepApply => 'Recuperando conversas e contatos';

  @override
  String get welcomeRestoreNote => 'O backup é descriptografado neste aparelho. O servidor não vê o conteúdo.';

  @override
  String get welcomeNewLoginTitle => 'É você entrando?';

  @override
  String get welcomeNewLoginBody => 'Um novo aparelho está pedindo acesso à sua conta. Permita só se ele for seu.';

  @override
  String get welcomeNewLoginUnknownDevice => 'Novo aparelho';

  @override
  String welcomeNewLoginTime(String time) {
    return 'Hoje às $time';
  }

  @override
  String get welcomeNewLoginSyncSection => 'O que levar para o novo aparelho';

  @override
  String get welcomeNewLoginApprove => 'Sim, sou eu';

  @override
  String get welcomeNewLoginDecline => 'Não — recusar o acesso';

  @override
  String get welcomeStart => 'Começar';

  @override
  String get welcomeDesktopChooseTitle => 'Conecte este computador';

  @override
  String get welcomeDesktopChooseBody => 'O jeito mais rápido é pelo celular que já tem o Secretly. Todas as conversas vêm para cá.';

  @override
  String get welcomeOr => 'ou';

  @override
  String get welcomeDesktopNewAccount => 'Nova conta';

  @override
  String get welcomeMoreInfo => 'Saiba mais';

  @override
  String get welcomeDesktopQrTitle => 'Escaneie com o celular';

  @override
  String welcomeDesktopUsePhonePrompt(String link) {
    return 'Está com um celular com o Secretly? $link — assim o celular não perde o acesso.';
  }

  @override
  String get welcomeDesktopUsePhoneLink => 'Entre por ele';

  @override
  String get welcomeDesktopTakeOverUsePhone => 'Conectar pelo celular';

  @override
  String get welcomeDesktopKitKeepApart => 'Guarde fora deste computador — num pendrive ou na nuvem.';

  @override
  String get pickerDone => 'OK';

  @override
  String get chatSwipeMute => 'Silenciar';

  @override
  String get chatSwipeUnmute => 'Com som';

  @override
  String get iconStyleClassic => 'Clássico';

  @override
  String get iconStyleGlossy => 'Brilhante';

  @override
  String get iconStyleClay => 'Argila';

  @override
  String get iconStyleFrost => 'Fosco';

  @override
  String get iconStylePastel => 'Pastel';

  @override
  String get iconStyleNeon => 'Neon';

  @override
  String get iconStyleAurora => 'Aurora';

  @override
  String get iconStyleCircles => 'Círculos';

  @override
  String get iconStyleStickers => 'Adesivos';

  @override
  String get iconStyleMono => 'Monolito';

  @override
  String get iconStyleGlass => 'Liquid Glass';

  @override
  String get settingsRowReliability => 'Confiabilidade';

  @override
  String get settingsRowNeedsAttention => 'Requer atenção';

  @override
  String get settingsRowPower => 'Energia';

  @override
  String get settingsRowPowerSub => 'Menos aquecimento e consumo de bateria';

  @override
  String get settingsRowSystemNotice => 'Há uma mensagem do sistema';

  @override
  String get settingsRowInvite => 'Convidar amigos';

  @override
  String get settingsRowDonate => 'Apoiar o Secretly';

  @override
  String get settingsRowSupport => 'Suporte';

  @override
  String get settingsRowPolicy => 'Política de privacidade';

  @override
  String get settingsRowAbout => 'Sobre o Secretly';

  @override
  String get settingsProfileCardSub => 'Secretly ID, perfil QR';

  @override
  String get settingsProfileQr => 'Código QR do perfil';

  @override
  String settingsSearchNoResults(String query) {
    return 'Nenhum resultado para “$query”';
  }

  @override
  String get settingsPremiumTeaser => 'Mais limites, temas, molduras e muito mais';

  @override
  String get appearanceTitle => 'Aparência';

  @override
  String get appearanceResetTitle => 'Redefinir a aparência?';

  @override
  String get appearanceResetBody => 'O modo, o tema, o fundo, o papel de parede, os balões, o tamanho do texto, as cores e o estilo dos ícones voltam ao padrão. As configurações de proteção e o ícone do app não mudam.';

  @override
  String get appearanceTabTheme => 'Tema';

  @override
  String get appearanceTabThemeDesc => 'Modo e cores da interface';

  @override
  String get appearanceTabWallpaper => 'Papel de parede';

  @override
  String get appearanceTabWallpaperDesc => 'Fundo dentro das conversas';

  @override
  String get appearanceTabBubbles => 'Balões';

  @override
  String get appearanceTabIcons => 'Ícones';

  @override
  String get appearanceTabIconsDesc => 'Estilo dos ícones das configurações';

  @override
  String get appearanceTabAppIcon => 'Ícone';

  @override
  String get appearanceTabAppIconDesc => 'Ícone na tela inicial';

  @override
  String get appearanceTabBehavior => 'Comportamento';

  @override
  String get appearanceTabBehaviorDesc => 'Proteção e visibilidade';

  @override
  String get appearanceModeLight => 'Claro';

  @override
  String get appearanceModeDark => 'Escuro';

  @override
  String get appearanceModeAuto => 'Auto';

  @override
  String get appearanceAllWallpapers => 'Mais';

  @override
  String get appearanceNickColors => 'Cor dos nomes nas respostas';

  @override
  String get appearanceIndicatorColors => 'Cor dos tiques e indicadores';

  @override
  String appearanceTabPosition(int current, int total) {
    return 'Categoria $current de $total';
  }

  @override
  String get appearancePrevTab => 'Categoria anterior';

  @override
  String get appearanceNextTab => 'Próxima categoria';

  @override
  String get appearanceModified => 'alterado';

  @override
  String get appearanceHideScreen => 'Ocultar o conteúdo da tela';

  @override
  String get appearanceHideScreenAndroid => 'Capturas e gravação de tela ficam bloqueadas e a prévia do app fica vazia. O compartilhamento de tela e algumas ferramentas de acessibilidade deixam de funcionar.';

  @override
  String get appearanceHideScreenIos => 'O conteúdo fica oculto no seletor de apps. O iOS não permite que apps bloqueiem capturas de tela.';

  @override
  String get appearanceHideScreenRefused => 'O sistema recusou a configuração: o conteúdo da tela não está oculto.';

  @override
  String get appearanceAppIconAndroidNote => 'O ícone muda quando a tela inicial for atualizada; pode levar alguns segundos.';

  @override
  String get desktopAppearanceIconStyle => 'Estilo dos ícones';

  @override
  String get desktopAppearanceIconStyleHint => 'Ícones das seções de configurações. Cada dispositivo guarda sua própria escolha.';

  @override
  String get appearanceTabText => 'Texto';

  @override
  String get appearanceTabTextDesc => 'Tamanho, nomes, tiques';

  @override
  String get appearanceTabBackground => 'Fundo';

  @override
  String get appearanceTabBackgroundDesc => 'Fundos suaves e desfocados para os temas escuro e claro';

  @override
  String get appearanceTabBubblesShapeDesc => 'Cor e forma das mensagens';

  @override
  String get appearanceTextSize => 'Tamanho do texto';

  @override
  String get appearanceBubbleRadius => 'Arredondamento dos cantos';

  @override
  String get appBackdropTheme => 'Do tema';

  @override
  String get appBackdropDusk => 'Crepúsculo';

  @override
  String get appBackdropOcean => 'Oceano';

  @override
  String get appBackdropSunset => 'Pôr do sol';

  @override
  String get appBackdropMint => 'Menta';

  @override
  String get appBackdropLavender => 'Lavanda';

  @override
  String get appBackdropPeach => 'Pêssego';

  @override
  String get appBackdropAurora => 'Aurora';

  @override
  String get appBackdropBerry => 'Frutas vermelhas';

  @override
  String get appBackdropAmber => 'Âmbar';

  @override
  String get appBackdropSilver => 'Prateado';

  @override
  String mvCounter(int current, int total) {
    return '$current de $total';
  }

  @override
  String get mvReply => 'Responder';

  @override
  String get mvForward => 'Encaminhar';

  @override
  String get mvEdit => 'Editar';

  @override
  String get mvShare => 'Compartilhar';

  @override
  String get mvDelete => 'Excluir';

  @override
  String get mvMenu => 'Mais';

  @override
  String get mvSaveToGallery => 'Salvar na galeria';

  @override
  String get mvSaveAsFile => 'Salvar como arquivo';

  @override
  String get mvShowInChat => 'Mostrar na conversa';

  @override
  String get mvAllMedia => 'Todas as mídias';

  @override
  String mvAllMediaCount(int count) {
    return 'Todas as mídias · $count';
  }

  @override
  String get mvCopy => 'Copiar';

  @override
  String get mvCopied => 'Copiado';

  @override
  String get mvShowFullCaption => 'Mostrar tudo';

  @override
  String get mvDeletePhotoTitle => 'Excluir a foto?';

  @override
  String get mvDeleteVideoTitle => 'Excluir o vídeo?';

  @override
  String get mvDeleteOwnHint => 'Você pode excluir só para você ou para os dois.';

  @override
  String get mvDeleteOwnGroupHint => 'Você pode excluir só para você ou para todos.';

  @override
  String get mvDeleteTheirsHint => 'As fotos e vídeos de outras pessoas são excluídos só para você.';

  @override
  String get mvDeleteLocalHint => 'Será excluído só neste dispositivo.';

  @override
  String mvDeleteForBoth(String name) {
    return 'Excluir para mim e para $name';
  }

  @override
  String get mvDeleteForEveryone => 'Excluir para todos';

  @override
  String get mvDeleteForMeOnly => 'Excluir só para mim';

  @override
  String get mvDeleteForMe => 'Excluir para mim';

  @override
  String get mvPhotoDeleted => 'Foto excluída';

  @override
  String get mvVideoDeleted => 'Vídeo excluído';

  @override
  String get mvSavedToGallery => 'Salvo na galeria';

  @override
  String get mvChangesSaved => 'Alterações salvas';

  @override
  String get mvYou => 'Você';

  @override
  String get mvPlay => 'Reproduzir';

  @override
  String get mvPause => 'Pausar';

  @override
  String get mvReplay => 'Assistir de novo';

  @override
  String get mvMute => 'Desativar som';

  @override
  String get mvUnmute => 'Ativar som';

  @override
  String get mvSpeed => 'Velocidade';

  @override
  String get mvSeekBack => '−5 s';

  @override
  String get mvSeekForward => '+5 s';

  @override
  String get meDone => 'Concluído';

  @override
  String get meTabCrop => 'Recortar';

  @override
  String get meTabDraw => 'Desenho';

  @override
  String get meTabAdjust => 'Ajustes';

  @override
  String get meAspectFree => 'Livre';

  @override
  String get meAspectOriginal => 'Original';

  @override
  String get meReset => 'Redefinir';

  @override
  String get meRotate => 'Girar';

  @override
  String get meFlip => 'Espelhar';

  @override
  String get meStraighten => 'Endireitar';

  @override
  String get meToolPen => 'Caneta';

  @override
  String get meToolMarker => 'Marca-texto';

  @override
  String get meToolNeon => 'Neon';

  @override
  String get meToolEraser => 'Borracha';

  @override
  String get meToolText => 'Texto';

  @override
  String get meBrushSize => 'Espessura';

  @override
  String get meHintDraw => 'Desenhe com o dedo sobre a foto';

  @override
  String get meHintText => 'Toque na foto para adicionar texto';

  @override
  String get meHintEraser => 'Deslize sobre uma linha para apagá-la';

  @override
  String get meTextPlaceholder => 'Digite o texto';

  @override
  String get meTextBackground => 'Fundo';

  @override
  String get meTextHelp => 'Você pode arrastar o texto pela foto. Toque nele para editar.';

  @override
  String get meBrightness => 'Brilho';

  @override
  String get meContrast => 'Contraste';

  @override
  String get meSaturation => 'Saturação';

  @override
  String get meWarmth => 'Temperatura';

  @override
  String get meVignette => 'Vinheta';

  @override
  String get meCompare => 'Comparar';

  @override
  String get meUndo => 'Desfazer';

  @override
  String get meRedo => 'Refazer';

  @override
  String get meDiscardTitle => 'Descartar as alterações?';

  @override
  String get meDiscardBody => 'As alterações desta foto não serão salvas.';

  @override
  String get meDiscardAction => 'Descartar alterações';

  @override
  String mvDateToday(String time) {
    return 'hoje, $time';
  }

  @override
  String mvDateYesterday(String time) {
    return 'ontem, $time';
  }

  @override
  String get vnZoom => 'Zoom';

  @override
  String vnNoteTitle(String name) {
    return '$name · nota de vídeo';
  }

  @override
  String get vnScrubHint => 'Deslize para o lado para voltar';

  @override
  String get composerEmoji => 'Emojis, figurinhas e GIFs';

  @override
  String get emojiPanelKeyboard => 'Teclado';

  @override
  String get emojiPanelExpand => 'Expandir o painel';

  @override
  String get emojiPanelSearchHint => 'Buscar emojis: risada, gato, café';

  @override
  String get emojiPanelResults => 'Resultados';

  @override
  String get emojiPanelNothingFound => 'Nada encontrado. Tente “risada”, “gato” ou “café”.';

  @override
  String get emojiPanelFavoritesEmpty => 'Toque e segure uma figurinha para adicioná-la aos favoritos';

  @override
  String get emojiPanelPreviewHint => 'Deslize pelas figurinhas e solte para ver o menu';

  @override
  String get emojiPanelGifTrending => 'Em alta';

  @override
  String get emojiPanelGifNotFound => 'Nenhum GIF encontrado';

  @override
  String get emojiPanelGifLaugh => 'Risada';

  @override
  String get emojiPanelGifLove => 'Amor';

  @override
  String get emojiPanelGifApproval => 'Aprovação';

  @override
  String get emojiPanelGifHello => 'Oi';

  @override
  String get emojiPanelGifHug => 'Abraço';

  @override
  String get emojiPanelGifCrying => 'Choro';

  @override
  String get emojiPanelGifExcited => 'Empolgação';

  @override
  String get emojiPanelGifThinking => 'Pensando';

  @override
  String get emojiPanelGifSleepy => 'Sono';

  @override
  String get emojiPanelGifAngry => 'Raiva';

  @override
  String get emojiPanelGifShocked => 'Choque';

  @override
  String get emojiPanelGifDance => 'Dança';

  @override
  String get emojiPanelGifParty => 'Festa';

  @override
  String get emojiPanelGifCats => 'Gatos';

  @override
  String get emojiPanelGifDogs => 'Cachorros';

  @override
  String get emojiPanelGifFire => 'Fogo';

  @override
  String get emojiPanelGifFood => 'Comida';

  @override
  String get emojiPanelGifSport => 'Esporte';

  @override
  String emojiPanelStickerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count figurinhas',
      one: '$count figurinha',
    );
    return '$_temp0';
  }

  @override
  String get chatListTimeNow => 'agora';

  @override
  String chatListTimeMinutes(int count) {
    return '$count min';
  }

  @override
  String get chatListCallInProgress => 'Chamada em andamento';

  @override
  String get chatListCallRinging => 'Chamando…';

  @override
  String get eliteBadgeTeamTitle => 'Equipe Secretly';

  @override
  String get eliteBadgeTeamBody => 'Este selo confirma que o usuário faz parte da equipe de desenvolvimento do Secretly.';

  @override
  String get eliteBadgeStatusLabel => 'Status';

  @override
  String get eliteBadgeRoleFounder => 'Fundador';

  @override
  String get eliteBadgeRoleTester => 'Testador';

  @override
  String get mvEditedTitle => 'Foto editada';

  @override
  String get mvEditedHint => 'O original não muda — uma cópia editada será enviada.';

  @override
  String get mvEditedSend => 'Enviar cópia';

  @override
  String get mvEditedDiscard => 'Descartar alterações';

  @override
  String get mvEditedSent => 'Foto editada enviada';

  @override
  String get chatTranslateMenuItem => 'Tradução';

  @override
  String get chatTranslateSheetTitle => 'Tradução nesta conversa';

  @override
  String get chatTranslateModeLabel => 'Modo';

  @override
  String get chatTranslateModeInherit => 'Como nas Configurações';

  @override
  String get chatTranslateModeOff => 'Desativada';

  @override
  String get chatTranslateModeButton => 'Botão “Traduzir”';

  @override
  String get chatTranslateModeAuto => 'Traduzir automaticamente';

  @override
  String get chatTranslateFrom => 'Traduzir de';

  @override
  String get chatTranslateTo => 'Traduzir para';

  @override
  String get chatTranslateAutoDetect => 'Detectar automaticamente';

  @override
  String get chatTranslateAppLanguage => 'Idioma do aplicativo';

  @override
  String get chatTranslateReset => 'Redefinir para as Configurações';

  @override
  String get chatTranslateSameLanguagePair => 'O idioma de origem e o de destino são iguais';

  @override
  String get chatTranslateAllLanguages => 'Todos os idiomas';

  @override
  String get chatTranslatePrivacyNote => 'A tradução é feita no celular — o texto não é enviado para lugar nenhum. O pacote de idioma é baixado uma vez.';

  @override
  String get pinnedMessageUnavailable => 'Mensagem indisponível neste dispositivo';

  @override
  String get reactionAllEmoji => 'Todos os emojis';

  @override
  String get composerRecordVoice => 'Mensagem de voz';

  @override
  String get composerRecordVideo => 'Mensagem de vídeo';

  @override
  String get composerRecordHint => 'Segure para gravar; toque para alternar';

  @override
  String get videoNoteHintTooShort => 'Curto demais — segure por mais tempo';

  @override
  String get videoNoteHintLimitReached => 'Limite atingido — 1 minuto';

  @override
  String get videoNoteHintRetake => 'Segure o botão para gravar de novo';

  @override
  String get videoNoteHintNoPermission => 'O vídeo precisa de câmera e microfone';

  @override
  String get videoNoteHintCameraFailed => 'Câmera indisponível — tente novamente';

  @override
  String get videoNoteRecSlideToCancel => 'Deslize para a esquerda para cancelar';

  @override
  String get videoNoteRecReleaseToDelete => 'Solte para excluir';

  @override
  String get videoNoteRecPause => 'Pausar';

  @override
  String get videoNoteRecResume => 'Continuar';

  @override
  String get videoNoteRecStop => 'Parar e ver';

  @override
  String get videoNoteRecDelete => 'Excluir';

  @override
  String get videoNoteRecRetake => 'Gravar de novo';

  @override
  String get videoNoteRecLooped => 'em loop';

  @override
  String get videoNoteRecFlip => 'Trocar câmera';

  @override
  String get videoNoteRecLight => 'Luz';

  @override
  String get videoNoteRecPlay => 'Reproduzir';

  @override
  String get videoNoteRecTrimStart => 'Início do clipe';

  @override
  String get videoNoteRecTrimEnd => 'Fim do clipe';

  @override
  String get videoNoteRecCameraUnavailable => 'Câmera indisponível';

  @override
  String get voiceHintHoldToRecord => 'Segure para gravar um áudio';

  @override
  String get voiceHintTooShort => 'Curto demais — segure por mais tempo';

  @override
  String get voiceHintNoPermission => 'Sem acesso ao microfone';

  @override
  String get voiceHintFailed => 'Não foi possível gravar o áudio';

  @override
  String get voiceRecSlideToCancel => 'Deslize para cancelar';

  @override
  String get voiceRecReleaseToDelete => 'Solte para apagar';

  @override
  String get voiceRecDeleted => 'Gravação apagada';

  @override
  String get voiceRecStop => 'Parar e ouvir';

  @override
  String get voiceRecPlay => 'Reproduzir';

  @override
  String get voiceRecPause => 'Pausa';

  @override
  String get emojiCategorySmileys => 'Emoticons';

  @override
  String get emojiCategoryPeople => 'Pessoas';

  @override
  String get emojiCategoryAnimals => 'Animais e natureza';

  @override
  String get emojiCategoryFood => 'Comida e bebida';

  @override
  String get emojiCategoryTravel => 'Viagens e lugares';

  @override
  String get emojiCategoryActivities => 'Atividades';

  @override
  String get emojiCategoryObjects => 'Objetos';

  @override
  String get emojiCategorySymbols => 'Símbolos';

  @override
  String get emojiCategoryFlags => 'Bandeiras';

  @override
  String get voicePlaybackSpeed => 'Velocidade de reprodução';

  @override
  String get mvVideoOpenFailed => 'Não foi possível abrir o vídeo';

  @override
  String get mvRetry => 'Tentar novamente';

  @override
  String get mvVideoBuffering => 'Carregando vídeo…';

  @override
  String get appIconChangeFailed => 'Não foi possível alterar o ícone do app. Tente novamente.';

  @override
  String get chatUnreadMessagesDivider => 'Mensagens não lidas';

  @override
  String get premiumHubTitle => 'Premium';

  @override
  String get premiumHubRestore => 'Restaurar';

  @override
  String get premiumHubChipFree => 'Plano gratuito';

  @override
  String get premiumHubChipActive => 'Premium ativo';

  @override
  String get premiumHubHeroFree => 'Secretly Premium';

  @override
  String get premiumHubHeroPremium => 'Parabéns!';

  @override
  String get premiumHubSubFree => 'Molduras, papéis de parede animados, transcrição de áudios e limites maiores. Veja o que a assinatura libera.';

  @override
  String get premiumHubSubPremium => 'Tudo abaixo já está liberado. Obrigado por apoiar o Secretly.';

  @override
  String get premiumHubSeenAs => 'Assim te veem nas conversas';

  @override
  String get premiumHubPlan => 'Plano';

  @override
  String get premiumHubPlanPremium => 'Premium';

  @override
  String get premiumHubPlanLifetime => 'Premium · Vitalício';

  @override
  String get premiumHubPlanTeam => 'Premium · Equipe';

  @override
  String get premiumHubPlanLegacy => 'Premium · Apoio inicial';

  @override
  String get premiumHubRenews => 'Próxima renovação';

  @override
  String get premiumHubPayment => 'Pagamento';

  @override
  String get premiumHubOneTime => 'pagamento único';

  @override
  String get premiumHubManage => 'Gerenciar assinatura';

  @override
  String get premiumHubFramesCovers => 'MOLDURAS E CAPAS';

  @override
  String get premiumHubAll => 'Todos';

  @override
  String get premiumHubFramesNote => 'Algumas molduras e capas são grátis. O Premium libera o resto.';

  @override
  String get premiumHubGroupProfile => 'PERFIL';

  @override
  String get premiumHubGroupChats => 'CONVERSAS E ESTILO';

  @override
  String get premiumHubGroupFeatures => 'RECURSOS';

  @override
  String get premiumHubStatusName => 'Status com emoji';

  @override
  String get premiumHubStatusDesc => 'Um emoji ao lado do nome nas conversas e no perfil';

  @override
  String get premiumHubBadgeName => 'Selo Premium';

  @override
  String get premiumHubBadgeDesc => 'Uma marca Premium ao lado do seu nome';

  @override
  String get premiumHubVideoName => 'Avatar em vídeo';

  @override
  String get premiumHubVideoDesc => 'Um vídeo curto no lugar da foto';

  @override
  String get premiumHubCoverName => 'Capa própria';

  @override
  String get premiumHubCoverDesc => 'Uma foto ou vídeo na capa do perfil';

  @override
  String get premiumHubWallpaperName => 'Papéis de parede animados';

  @override
  String get premiumHubWallpaperDesc => 'Papéis de parede animados e temas premium';

  @override
  String get premiumHubStickersName => 'Figurinhas premium';

  @override
  String get premiumHubStickersDesc => 'Pacotes de figurinhas premium';

  @override
  String get premiumHubAppIconName => 'Ícone do app';

  @override
  String get premiumHubAppIconDesc => 'Ícones premium na tela inicial';

  @override
  String get premiumHubRingtonesName => 'Toques';

  @override
  String get premiumHubRingtonesDesc => 'Seus próprios sons de chamada e mensagens';

  @override
  String get premiumHubVoiceName => 'IA: voz para texto';

  @override
  String get premiumHubVoiceDesc => 'Transcrição de áudios no próprio aparelho';

  @override
  String get premiumHubVoiceSample => 'Chego às 7';

  @override
  String get premiumHubDevicesName => 'Vários dispositivos';

  @override
  String get premiumHubDevicesDesc => 'Secretly no computador e em outros aparelhos';

  @override
  String premiumHubFilesName(String size) {
    return 'Arquivos de até $size';
  }

  @override
  String premiumHubFilesDesc(String size) {
    return 'Em vez de $size no plano gratuito';
  }

  @override
  String premiumHubCallsName(int count) {
    return 'Chamadas com até $count pessoas';
  }

  @override
  String premiumHubCallsDesc(int count) {
    return 'Em vez de $count no plano gratuito';
  }

  @override
  String get premiumHubGroupsName => 'Mais grupos e salas próprios';

  @override
  String premiumHubGroupsDesc(int premium, int free) {
    return 'Até $premium em vez de $free, sem limite para participar';
  }

  @override
  String get premiumHubLimits => 'LIMITES: FREE E PREMIUM';

  @override
  String get premiumHubColFree => 'Free';

  @override
  String get premiumHubColPremium => 'Premium';

  @override
  String get premiumHubLimitFiles => 'Arquivos';

  @override
  String get premiumHubLimitCalls => 'Participantes da chamada';

  @override
  String get premiumHubLimitOwnGroups => 'Grupos e salas próprios';

  @override
  String get premiumHubLimitJoinedGroups => 'Grupos em que você participa';

  @override
  String get premiumHubLimitDevices => 'Aparelhos';

  @override
  String get premiumHubLimitCosmetics => 'Molduras e capas';

  @override
  String get premiumHubUnlimited => 'sem limite';

  @override
  String get premiumHubSeveral => 'vários';

  @override
  String get premiumHubSome => 'alguns';

  @override
  String get premiumHubAllValue => 'todos';

  @override
  String get premiumHubSoon => 'EM BREVE NO PREMIUM';

  @override
  String get premiumHubSoonChip => 'Em breve';

  @override
  String get premiumHubSoonSpaces => 'Spaces: canais e comunidades';

  @override
  String get premiumHubSoonStickers => 'Seus próprios pacotes de figurinhas';

  @override
  String get premiumHubSoonStories => 'Histórias que desaparecem';

  @override
  String get premiumHubSoonWatch => 'Assistir vídeos juntos nas chamadas';

  @override
  String get premiumHubSoonHd => 'Videochamadas HD e supressão de ruído';

  @override
  String get premiumHubGet => 'Assinar Premium';

  @override
  String premiumHubSizeMb(int n) {
    return '$n MB';
  }

  @override
  String premiumHubSizeGb(int n) {
    return '$n GB';
  }

  @override
  String get premiumHubLogoHint => 'Logo do Secretly feito de vaga-lumes. Arraste para inclinar.';

  @override
  String get translucentCardsTitle => 'Cartões translúcidos';

  @override
  String get translucentCardsSubtitle => 'Os cartões de configurações, perfis e janelas deixam o fundo aparecer. Desative para cartões opacos.';

  @override
  String get teamCoversTitle => 'Equipe Secretly';

  @override
  String get teamCoversSubtitle => 'Capas privadas. Não estão no catálogo: só a equipe pode escolhê-las, e todos as veem no seu perfil.';

  @override
  String get settingsStyleSection => 'Estilo';

  @override
  String get whatsNewTitle => 'Conheça o Secretly 1.9';

  @override
  String get whatsNewSubtitle => 'Mais rápido, mais silencioso e ainda mais profissional.';

  @override
  String get whatsNewOpen => 'Novidades';

  @override
  String get whatsNewLater => 'Mais tarde';

  @override
  String get whatsNewHeader => 'Novidades da 1.9';

  @override
  String get whatsNewNext => 'Próximo';

  @override
  String get whatsNewStart => 'Começar';

  @override
  String get whatsNewClose => 'Fechar';

  @override
  String get whatsNewCard1Title => 'Direto da notificação';

  @override
  String get whatsNewCard1Body => 'Toque em uma notificação — o chat abre na primeira mensagem não lida.';

  @override
  String get whatsNewCard2Title => 'Um novo visual';

  @override
  String get whatsNewCard2Body => 'Ilhas, painéis e a barra de pastas — mais calmo e limpo.';

  @override
  String get whatsNewCard3Title => 'Seu estilo';

  @override
  String get whatsNewCard3Body => 'Tema, fundo, balões e ícone — tudo em “Estilo”.';

  @override
  String get whatsNewCard4Title => 'Um perfil com vida';

  @override
  String get whatsNewCard4Body => 'Capas e molduras animadas, e um só gesto para entrar no perfil.';

  @override
  String get whatsNewCard5Title => 'Mensagens';

  @override
  String get whatsNewCard5Body => 'Novo campo de texto, emoji, áudios e vídeos curtos, e editor de fotos.';

  @override
  String get whatsNewCard6Title => 'Emoções';

  @override
  String get whatsNewCard6Body => 'Reações que voam e 63 emoji com efeito em tela cheia.';

  @override
  String get whatsNewDemoSender => 'Alice';

  @override
  String get whatsNewDemoMessage => 'Pode dar uma olhada hoje à noite?';

  @override
  String get whatsNewDemoNow => 'agora';

  @override
  String get whatsNewSettingsRow => 'Novidades da 1.9';

  @override
  String get penHintSearch => 'Busca por usuário e contatos';

  @override
  String get penHintStyle => 'Tema, fundo, balões, ícone';

  @override
  String get penHintPanels => 'Transparente ou sólido';

  @override
  String get penHintCovers => 'Capas animadas';

  @override
  String get penHintEmoji => 'Emoji, figurinhas, GIF';

  @override
  String get penHintReactions => 'Toque e segure para reagir';

  @override
  String get stickerPremiumPackSafe => 'Cofre secreto';

  @override
  String get stickerPremiumPackPixel => 'Pixel';

  @override
  String get stickerPremiumSubtitle => 'Stickers animados para assinantes Premium';

  @override
  String get stickerPremiumUnlock => 'Desbloquear com Premium';

  @override
  String get stickerPackKids => 'Pequenos';

  @override
  String get meToolArrow => 'Seta';

  @override
  String get desktopMenuCopyImage => 'Copiar imagem';

  @override
  String get desktopMenuCopyFile => 'Copiar arquivo';

  @override
  String get desktopImageCopied => 'Imagem copiada';

  @override
  String desktopFilesCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos copiados',
      one: 'Arquivo copiado',
    );
    return '$_temp0';
  }

  @override
  String get desktopCopyMediaFailed => 'Não foi possível copiar';

  @override
  String get desktopDropFilesTitle => 'Enviar sem compressão';

  @override
  String get desktopDropFilesHint => 'Como arquivos, na qualidade original';

  @override
  String get desktopDropQuickTitle => 'Enviar rapidamente';

  @override
  String get desktopDropQuickHint => 'Fotos e vídeos, comprimidos';
}
