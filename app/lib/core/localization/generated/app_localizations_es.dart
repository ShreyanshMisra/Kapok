// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appVersion => '1.0.0';

  @override
  String get login => 'Iniciar Sesión';

  @override
  String get createAccount => 'Crear Cuenta';

  @override
  String get email => 'Correo Electrónico';

  @override
  String get password => 'Contraseña';

  @override
  String get confirmPassword => 'Confirmar Contraseña';

  @override
  String get name => 'Nombre';

  @override
  String get forgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get signOut => 'Cerrar Sesión';

  @override
  String get admin => 'Administrador';

  @override
  String get teamLeader => 'Líder de Equipo';

  @override
  String get teamMember => 'Miembro del Equipo';

  @override
  String get medical => 'Médico';

  @override
  String get engineering => 'Ingeniería';

  @override
  String get carpentry => 'Carpintería';

  @override
  String get plumbing => 'Plomería';

  @override
  String get construction => 'Construcción';

  @override
  String get electrical => 'Eléctrico';

  @override
  String get supplies => 'Suministros';

  @override
  String get transportation => 'Transporte';

  @override
  String get other => 'Otro';

  @override
  String get home => 'Inicio';

  @override
  String get map => 'Mapa';

  @override
  String get tasks => 'Tareas';

  @override
  String get teams => 'Equipos';

  @override
  String get profile => 'Perfil';

  @override
  String get about => 'Acerca de';

  @override
  String get settings => 'Configuración';

  @override
  String get createTask => 'Crear Tarea';

  @override
  String get editTask => 'Editar Tarea';

  @override
  String get deleteTask => 'Eliminar Tarea';

  @override
  String get taskName => 'Nombre de la Tarea';

  @override
  String get taskDescription => 'Descripción de la Tarea';

  @override
  String get taskSeverity => 'Gravedad de la Tarea';

  @override
  String get taskCompleted => 'Tarea Completada';

  @override
  String get assignedTo => 'Asignado a';

  @override
  String get teamName => 'Nombre del Equipo';

  @override
  String get location => 'Ubicación';

  @override
  String get myTasks => 'Mis Tareas';

  @override
  String get teamTasks => 'Tareas del Equipo';

  @override
  String get allTasks => 'Todas las Tareas';

  @override
  String get noTasksYet => 'Aún No Hay Tareas';

  @override
  String get createYourFirstTaskToGetStarted =>
      'Crea tu primera tarea para comenzar con la coordinación de respuesta a desastres';

  @override
  String get errorLoadingTasks => 'Error al Cargar Tareas';

  @override
  String get retry => 'Reintentar';

  @override
  String get completed => 'Completada';

  @override
  String get high => 'Alta';

  @override
  String get medium => 'Media';

  @override
  String get low => 'Baja';

  @override
  String get assignedToLabel => 'Asignado a';

  @override
  String get assignedToNone => 'Asignado a nadie';

  @override
  String get pending => 'Pendiente';

  @override
  String get dueDate => 'Fecha de vencimiento';

  @override
  String get searchTasks => 'Buscar tareas...';

  @override
  String get allStatuses => 'Todos los Estados';

  @override
  String get allPriorities => 'Todas las Prioridades';

  @override
  String get unassignedTasks => 'Sin Asignar';

  @override
  String get deletedUser => 'Usuario eliminado';

  @override
  String get clearFilters => 'Limpiar Filtros';

  @override
  String get filterByStatus => 'Filtrar por Estado';

  @override
  String get filterByPriority => 'Filtrar por Prioridad';

  @override
  String get filterByAssignment => 'Filtrar por Asignación';

  @override
  String get noTasksMatchFilters =>
      'No Hay Tareas que Coincidan con los Filtros';

  @override
  String get tryAdjustingFilters =>
      'Intenta ajustar tus filtros para ver más resultados';

  @override
  String get taskCategory => 'Categoría de Tarea';

  @override
  String get allCategories => 'Todas las Categorías';

  @override
  String get filterByCategory => 'Filtrar por Categoría';

  @override
  String get category => 'Categoría';

  @override
  String get pastDay => 'Último Día';

  @override
  String get pastWeek => 'Última Semana';

  @override
  String get validationEmailRequired => 'El correo es requerido';

  @override
  String get validationEmailInvalid => 'Por favor ingrese un correo válido';

  @override
  String get validationPasswordRequired => 'La contraseña es requerida';

  @override
  String get validationPasswordTooShort =>
      'La contraseña debe tener al menos 6 caracteres';

  @override
  String get validationPasswordsNoMatch => 'Las contraseñas no coinciden';

  @override
  String get validationNameRequired => 'El nombre es requerido';

  @override
  String get validationNameTooShort =>
      'El nombre debe tener al menos 2 caracteres';

  @override
  String get validationNameTooLong =>
      'El nombre debe tener menos de 50 caracteres';

  @override
  String get validationTeamCodeRequired => 'El código de equipo es requerido';

  @override
  String get validationTeamCodeTooShort =>
      'El código debe tener al menos 4 caracteres';

  @override
  String get validationTeamCodeTooLong =>
      'El código debe tener menos de 20 caracteres';

  @override
  String get validationTeamCodeAlphanumeric =>
      'El código solo puede contener letras y números';

  @override
  String get validationTeamNameRequired => 'El nombre del equipo es requerido';

  @override
  String get validationTeamNameTooShort =>
      'El nombre debe tener al menos 3 caracteres';

  @override
  String get validationTeamNameTooLong =>
      'El nombre debe tener menos de 50 caracteres';

  @override
  String get validationTaskNameRequired => 'El nombre de la tarea es requerido';

  @override
  String get validationTaskNameTooShort =>
      'El nombre debe tener al menos 3 caracteres';

  @override
  String get validationTaskNameTooLong =>
      'El nombre debe tener menos de 100 caracteres';

  @override
  String get validationTaskDescTooLong =>
      'La descripción debe tener menos de 500 caracteres';

  @override
  String get validationFieldRequired => 'Este campo es requerido';

  @override
  String get oneStar => '1 Estrella';

  @override
  String get twoStars => '2 Estrellas';

  @override
  String get threeStars => '3 Estrellas';

  @override
  String get inProgress => 'En Progreso';

  @override
  String get severity1 => 'Baja (1)';

  @override
  String get severity2 => 'Baja-Media (2)';

  @override
  String get severity3 => 'Media (3)';

  @override
  String get severity4 => 'Alta (4)';

  @override
  String get severity5 => 'Crítica (5)';

  @override
  String get createTeam => 'Crear Equipo';

  @override
  String get joinTeam => 'Unirse al Equipo';

  @override
  String get teamCode => 'Código del Equipo';

  @override
  String get teamMembers => 'Miembros del Equipo';

  @override
  String get removeMember => 'Eliminar Miembro';

  @override
  String get closeTeam => 'Cerrar Equipo';

  @override
  String get currentLocation => 'Ubicación Actual';

  @override
  String get searchLocation => 'Buscar Ubicación';

  @override
  String get editProfile => 'Editar Perfil';

  @override
  String get role => 'Rol';

  @override
  String get profession => 'Profesión';

  @override
  String get changeProfession => 'Cambiar profesión';

  @override
  String changeProfessionFor(String name) {
    return 'Cambiar profesión de $name';
  }

  @override
  String professionChangedTo(String name, String profession) {
    return 'La profesión de $name cambió a $profession';
  }

  @override
  String get language => 'Idioma';

  @override
  String get english => 'English';

  @override
  String get spanish => 'Español';

  @override
  String get locationServices => 'Servicios de Ubicación';

  @override
  String get appearance => 'Apariencia';

  @override
  String get theme => 'Tema';

  @override
  String get data => 'Datos';

  @override
  String get clearCache => 'Limpiar Caché';

  @override
  String cachedLocallyKB(int kb) {
    return '~$kb KB en caché local';
  }

  @override
  String get unsyncedChangesTitle => 'Cambios sin sincronizar';

  @override
  String unsyncedChangesMessage(int count) {
    return 'Tienes $count cambio(s) que aún no se han subido. Si cierras sesión, se descartarán permanentemente. Para conservarlos, conéctate a internet y espera a que termine la sincronización antes de cerrar sesión.';
  }

  @override
  String get signOutAnyway => 'Cerrar sesión de todos modos';

  @override
  String get appVersionLabel => 'Versión de la Aplicación';

  @override
  String get privacyPolicy => 'Política de Privacidad';

  @override
  String get termsOfService => 'Términos de Servicio';

  @override
  String get close => 'Cerrar';

  @override
  String get continueText => 'Continuar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get clear => 'Limpiar';

  @override
  String get selectTheme => 'Seleccionar Tema';

  @override
  String get system => 'Predeterminado';

  @override
  String get light => 'Claro';

  @override
  String get dark => 'Oscuro';

  @override
  String get allowAppToAccessYourLocationForTaskMapping =>
      'Permitir que la aplicación acceda a tu ubicación para mapeo de tareas';

  @override
  String get cacheClearedSuccessfully => 'Caché limpiado exitosamente';

  @override
  String get offlineBanner =>
      'Sin conexión — los cambios se sincronizarán al conectarse';

  @override
  String get syncError => 'Error de sincronización';

  @override
  String get lastSynced => 'Última sincronización';

  @override
  String get statusHistory => 'Historial de Estado';

  @override
  String get loading => 'Cargando...';

  @override
  String get syncing => 'Sincronizando...';

  @override
  String get offline => 'Sin Conexión';

  @override
  String get online => 'En Línea';

  @override
  String get error => 'Error';

  @override
  String get success => 'Éxito';

  @override
  String get warning => 'Advertencia';

  @override
  String get info => 'Información';

  @override
  String get passwordsDoNotMatch => 'Las contraseñas no coinciden';

  @override
  String get confirmSignOut => '¿Estás seguro de que quieres cerrar sesión?';

  @override
  String get confirmCloseTeam =>
      '¿Estás seguro de que quieres cerrar este equipo?';

  @override
  String get confirmRemoveMember =>
      '¿Estás seguro de que quieres eliminar este miembro?';

  @override
  String get viewTermsOfService => 'Ver Términos de Servicio';

  @override
  String get iAgree => 'Acepto';

  @override
  String get pleaseReadAndAgreeToTheFollowingTerms =>
      'Por favor lee y acepta los siguientes términos:';

  @override
  String get iHaveReadAndAgreeToTheTermsOfService =>
      'He leído y acepto los Términos de Servicio';

  @override
  String get pleaseAgreeToTheTermsOfServiceToContinue =>
      'Por favor acepta los Términos de Servicio para continuar.';

  @override
  String get termsOfServiceAccepted => 'Términos de Servicio aceptados';

  @override
  String get taskUpdated => 'Tarea actualizada exitosamente';

  @override
  String get taskDeleted => 'Tarea eliminada exitosamente';

  @override
  String get permissionDenied => 'Permiso denegado';

  @override
  String get locationPermissionDenied => 'Permiso de ubicación denegado';

  @override
  String get taskNotFound => 'Tarea no encontrada';

  @override
  String get teamNotFound => 'Equipo no encontrado';

  @override
  String get signIn => 'Iniciar Sesión';

  @override
  String get dontHaveAnAccount => '¿No tienes una cuenta? ';

  @override
  String get signUp => 'Registrarse';

  @override
  String get userNotAuthenticated => 'Usuario no autenticado';

  @override
  String get accountInformation => 'Información de la Cuenta';

  @override
  String get teamId => 'ID del Equipo';

  @override
  String get userId => 'ID de Usuario';

  @override
  String get ourMission => 'Nuestra Misión';

  @override
  String get ourMissionDescription =>
      'Kapok está diseñado para ayudar a coordinar voluntarios para esfuerzos de respuesta a desastres. La aplicación permite que los equipos trabajen juntos de manera eficiente durante situaciones de crisis al proporcionar gestión de tareas en tiempo real, coordinación de equipos y servicios basados en ubicación.';

  @override
  String get keyFeatures => 'Características Clave';

  @override
  String get keyFeaturesDescription =>
      '• Gestión y asignación de tareas en tiempo real\n• Creación de equipos y coordinación de miembros\n• Mapeo de tareas basado en ubicación\n• Funcionalidad sin conexión para áreas remotas\n• Soporte bilingüe (Inglés y Español)\n• Control de acceso basado en roles\n• Autenticación segura y transferencia de datos cifrada';

  @override
  String get technology => 'Tecnología';

  @override
  String get technologyDescription =>
      'Kapok está construido usando tecnologías móviles incluyendo Flutter para desarrollo multiplataforma, Firebase para servicios backend, y Mapbox para servicios de ubicación. La aplicación está diseñada para funcionar en áreas con conectividad limitada a Internet.';

  @override
  String get builtWithLove =>
      'Construido con ❤️ para coordinación de respuesta a desastres.';

  @override
  String get legal => 'Legal';

  @override
  String get legalDescription =>
      '© 2026 A Fair Resolution, LLC. Todos los derechos reservados. Kapok es propiedad de A Fair Resolution, LLC. Kapok está diseñado para asistir en la coordinación de respuesta a desastres. Los usuarios son responsables de sus datos y uso de la aplicación y deben cumplir con todas las leyes aplicables.';

  @override
  String get acknowledgements => 'Agradecimientos';

  @override
  String get acknowledgementsSubtitle =>
      'Las personas que hicieron Kapok posible';

  @override
  String get acknowledgementsIntro =>
      'Gracias a todos quienes inspiraron y asistieron en la creación de Kapok: voluntarios multidisciplinarios y multilingües de muchas naciones: desarrolladores de software, enfermeras, expertos en resolución de disputas en línea, abogados y familiares sobrevivientes de huracanes. Inspirados por la dedicación y resiliencia de los socorristas y sobrevivientes, buscamos aprovechar la tecnología para asistir en la prevención y respuesta ante desastres.';

  @override
  String get acknowledgementsProjectLeaders => 'Líderes del Proyecto';

  @override
  String get acknowledgementsProjectLeadersNames =>
      'Leah Wing\nNatasha Sustache';

  @override
  String get acknowledgementsInspiration => 'Inspiración';

  @override
  String get acknowledgementsInspirationNames =>
      'Natasha S.\nJustin J.\nRuth S.\nRoxanna G.\nKerry G.\nEleanor G.\nMelina A.\nOtros socorristas médicos de desastres';

  @override
  String get acknowledgementsThankYou => 'Gracias';

  @override
  String get acknowledgementsThankYouNames =>
      'Brian R.\nSiddartha S.\nNishant A.\nAparimit C.\nShreyansh M.\nBrian N.\nFuming Z.\nLimbani C.\nAdhiraj C.\nAdvait G.';

  @override
  String get acknowledgementsThanksAlsoTo => 'Gracias también a';

  @override
  String get acknowledgementsThanksAlsoToNames =>
      'Shriya S.\nNitya V.\nJonathan Z.\nKiran B. K.\nNgoc D. N.\nDia S.\nKhushi R.\nAastha A.\nArushi A.\nKhushii S.\nEric W.\nPaul D.\nKevin L.\nYona V.-A.\nSuryam G.\nShobhit M.\nEmmet H.\nBhargavi P.\nAtharva S.\nAhmed K.\nThuy N.\nAtonbara D.-K.\nNigel P.\nBryan C.\nGaurav S.\nTejovrash A.\nMethasith R.\nYasmeen M.\nBrijesh V.\nMena I.\nLuke T.\nAndrew T.\nAlbi M.\nNihar K.\nRishi P.\nPrasad A.\nSelena L.\nPhoebe L.\nRishab M.\nKhang N.\nAnh T.\nSnigdha T.\nYusef W.\nIan D’S.\nSapna P.\nShreya M.\nSarah W.\nEzinne O.\nDarrell M.\nEmma W.\nSha B.\nKhanh T. T. D.-M.\nChristopher G.\nJose A. O.\nJanet M.\nVikki R.\nCrystal P.\nVal N.\nChris D.\nSasha R.\nAshley W.\nJessica R.\nNoe H.\nA Fair Resolution, LLC';

  @override
  String get doNotEnterPersonalNamesNote =>
      'No ingrese el nombre de ninguna persona en la tarea.';

  @override
  String get lastUpdated => 'Última actualización';

  @override
  String get legalDraftNotice =>
      'Este documento es un borrador pendiente de revisión legal final. Los marcadores entre corchetes se completarán antes del lanzamiento público.';

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get deleteAccountWarningTitle => '¿Eliminar su cuenta?';

  @override
  String get deleteAccountWarningBody =>
      'Esto eliminará permanentemente su perfil y cerrará su sesión. Las tareas que creó o tiene asignadas se conservarán para su equipo pero serán anonimizadas (su nombre se reemplaza por \"deleted_user\"). Esta acción no se puede deshacer.';

  @override
  String get deleteAccountConfirmPrompt => 'Escriba ELIMINAR para confirmar';

  @override
  String get deleteAccountConfirmWord => 'ELIMINAR';

  @override
  String get deleteAccountPasswordPrompt =>
      'Ingrese su contraseña para confirmar su identidad';

  @override
  String get deleteAccountSuccess => 'Su cuenta ha sido eliminada.';

  @override
  String get accountRoleSwitchSubtitle =>
      'Los líderes de equipo pueden crear y administrar equipos';

  @override
  String get changeRoleTitle => '¿Cambiar su rol?';

  @override
  String get changeRoleToLeaderBody =>
      'Como líder de equipo puede crear equipos y administrar sus miembros y tareas. Puede volver a cambiar en cualquier momento.';

  @override
  String get changeRoleToMemberBody =>
      'Como miembro del equipo ya no podrá crear ni administrar equipos. Si lidera un equipo activo, transfiera el liderazgo primero.';

  @override
  String get changeRoleConfirm => 'Cambiar rol';

  @override
  String roleChangedTo(String role) {
    return 'Su rol ahora es $role.';
  }

  @override
  String get kapokIcon => 'Icono de Kapok';

  @override
  String get kapokIconDescription =>
      'Inspiración: El Árbol Viviente\n\nEn el corazón del diseño se encuentra un majestuoso árbol kapok, cuya copa extensa simboliza la robusta red de individuos unidos en una misión de respuesta a desastres. Cada hoja y rama representa los vínculos vitales entre los miembros del equipo, enfatizando la colaboración, la respuesta rápida y la fortaleza colectiva que impulsa la iniciativa de Kapok.';

  @override
  String get diggingDeeperTechRoots => 'Profundizando: Raíces Tecnológicas';

  @override
  String get diggingDeeperTechRootsDescription =>
      'Debajo del árbol, una intrincada red de raíces se despliega como una placa de circuito, ilustrando que la base de la operación de Kapok está profundamente integrada en tecnología avanzada. Esta fusión creativa de forma natural y precisión técnica habla de las estrategias modernas y adaptativas que el equipo emplea ante la adversidad. La aplicación Kapok fue hecha para ti.';

  @override
  String get myTeams => 'Mis Equipos';

  @override
  String get errorLoadingTeams => 'Error al cargar equipos';

  @override
  String get createNewTask => 'Crear Nueva Tarea';

  @override
  String get enterTaskTitle => 'Ingresa el título de la tarea';

  @override
  String get markAsCompleted => 'Marcar como Completada';

  @override
  String get save => 'Guardar';

  @override
  String get noTeamsYet => 'Aún No Hay Equipos';

  @override
  String get member => 'miembro';

  @override
  String get members => 'miembros';

  @override
  String get active => 'Activo';

  @override
  String get inactive => 'Inactivo';

  @override
  String get joinAnExistingTeamOrCreateANewOneToGetStarted =>
      'Únete a un equipo existente o crea uno nuevo para comenzar con la coordinación de respuesta a desastres.';

  @override
  String get taskTitle => 'Título de la Tarea';

  @override
  String get description => 'Descripción';

  @override
  String get priority => 'Prioridad';

  @override
  String get assignedToOptional => 'Asignado a (Opcional)';

  @override
  String get fullName => 'Nombre Completo';

  @override
  String get resetPassword => 'Restablecer Contraseña';

  @override
  String get resetYourPassword => 'Restablece Tu Contraseña';

  @override
  String get resetPasswordDescription =>
      'Ingresa tu dirección de correo electrónico y te enviaremos un enlace para restablecer tu contraseña.';

  @override
  String get resetPasswordEmailSentDescription =>
      'Hemos enviado un enlace para restablecer la contraseña a tu dirección de correo electrónico. Por favor revisa tu bandeja de entrada y sigue las instrucciones para restablecer tu contraseña.';

  @override
  String get emailAddress => 'Dirección de Correo Electrónico';

  @override
  String get sendResetEmail => 'Enviar Correo de Restablecimiento';

  @override
  String get emailSentSuccessfully => '¡Correo Enviado Exitosamente!';

  @override
  String get backToLogin => 'Volver al Inicio de Sesión';

  @override
  String get resetPasswordHelpText =>
      'Si no recibes un correo en unos minutos, revisa tu carpeta de spam o intenta nuevamente.';

  @override
  String passwordResetEmailSentTo(String email) {
    return 'Correo de restablecimiento de contraseña enviado a $email';
  }

  @override
  String get byCreatingAnAccountYouAgreeToOurTermsOfServiceAndPrivacyPolicy =>
      'Al crear una cuenta, aceptas nuestros Términos de Servicio y Política de Privacidad.';

  @override
  String get createNewTeam => 'Crear Nuevo Equipo';

  @override
  String get enterTeamName => 'Ingresa el nombre del equipo';

  @override
  String get descriptionOptional => 'Descripción (Opcional)';

  @override
  String get briefDescriptionOfTheTeamsPurpose =>
      'Breve descripción del propósito del equipo';

  @override
  String get teamLeaderBenefits => 'Funcionalidades del Líder de Equipo';

  @override
  String get teamLeaderBenefitsDescription =>
      '• Generar códigos de equipo para que los miembros se unan\n• Ver y gestionar todas las tareas del equipo\n• Asignar tareas a miembros del equipo\n• Editar prioridades de tareas y estado de finalización\n• Gestionar miembros del equipo';

  @override
  String get youMustBeLoggedInToCreateTeams =>
      'Debes iniciar sesión para crear equipos';

  @override
  String get joinATeam => 'Unirse a un Equipo';

  @override
  String get enterTheTeamCodeProvidedByYourTeamLeader =>
      'Ingresa el código del equipo proporcionado por tu líder de equipo';

  @override
  String get enter6CharacterTeamCode =>
      'Ingresa código de equipo de 6 caracteres';

  @override
  String get pleaseEnterATeamCode => 'Por favor ingresa un código de equipo';

  @override
  String get teamCodeMustBe6Characters =>
      'El código del equipo debe tener 6 caracteres';

  @override
  String get howToGetATeamCode => 'Cómo obtener un código de equipo';

  @override
  String get howToGetATeamCodeDescription =>
      'Pide a tu líder de equipo que te proporcione un código de equipo de 6 caracteres. Este código te permite unirte a su equipo y participar en la coordinación de respuesta a desastres.';

  @override
  String get youMustBeLoggedInToJoinTeams =>
      'Debes iniciar sesión para unirte a equipos';

  @override
  String successfullyJoinedTeam(String teamName) {
    return '¡Te uniste exitosamente al equipo \"$teamName\"!';
  }

  @override
  String get taskDetails => 'Detalles de la Tarea';

  @override
  String get openTask => 'Abrir tarea';

  @override
  String get saveChanges => 'Guardar Cambios';

  @override
  String get profileUpdatedSuccessfully => '¡Perfil actualizado exitosamente!';

  @override
  String get editTeam => 'Editar Equipo';

  @override
  String get leaveTeam => 'Dejar Equipo';

  @override
  String get teamCodeCopiedToClipboard =>
      'Código del equipo copiado al portapapeles';

  @override
  String get copyCode => 'Copiar Código';

  @override
  String get share => 'Compartir';

  @override
  String get remove => 'Eliminar';

  @override
  String get makeTeamLeader => 'Hacer Líder del Equipo';

  @override
  String get transferLeadership => 'Transferir Liderazgo';

  @override
  String get confirmTransferLeadership =>
      '¿Transferir el liderazgo a este miembro? Seguirás siendo miembro pero ya no serás el líder.';

  @override
  String get transferLeadershipSuccess => 'Liderazgo transferido exitosamente';

  @override
  String get transferLeadershipDiscoverHintEligible =>
      'Transferir liderazgo: abre el menú ⋮ arriba o expande un miembro abajo con cuenta de Líder de Equipo.';

  @override
  String get transferLeadershipNoEligibleExplanation =>
      'Solo puedes transferir el liderazgo a miembros que se registraron como Líder de Equipo. Las cuentas de Miembro de Equipo aún no pueden ser líderes. Invita a alguien con cuenta de Líder de Equipo, o pide a un miembro que cree esa cuenta y vuelva a unirse.';

  @override
  String get transferLeadershipMemberNotEligibleSubtitle =>
      'No puede recibir el liderazgo — se requiere cuenta de Líder de Equipo';

  @override
  String get action => 'Acción';

  @override
  String get viewTeam => 'Ver Equipo';

  @override
  String get deleteTeam => 'Eliminar Equipo';

  @override
  String get viewAllTeams => 'Ver Todos los Equipos';

  @override
  String get permissions => 'Permisos';

  @override
  String get editOwnTasks => 'Editar Tareas Propias';

  @override
  String get editAllTasks => 'Editar Todas las Tareas';

  @override
  String get yourRole => 'Tu Rol';

  @override
  String get statusLabel => 'Estado';

  @override
  String get titleLabel => 'Título';

  @override
  String get all => 'Todos';

  @override
  String get apply => 'Aplicar';

  @override
  String get unassigned => 'Sin asignar';

  @override
  String get ok => 'Aceptar';

  @override
  String get next => 'Siguiente';

  @override
  String get skip => 'Omitir';

  @override
  String get getStarted => 'Comenzar';

  @override
  String get help => 'Ayuda';

  @override
  String get edit => 'Editar';

  @override
  String get delete => 'Eliminar';

  @override
  String get dismiss => 'Descartar';

  @override
  String get created => 'Creada';

  @override
  String coordinatesValue(String coords) {
    return 'Coordenadas: $coords';
  }

  @override
  String get highPriority => 'Prioridad alta';

  @override
  String get mediumPriority => 'Prioridad media';

  @override
  String get lowPriority => 'Prioridad baja';

  @override
  String get synced => 'Sincronizado';

  @override
  String pendingCount(String count) {
    return '$count pendientes';
  }

  @override
  String get pageNotFound => 'Página no encontrada';

  @override
  String get pageNotFoundDescription => 'La página que busca no existe.';

  @override
  String get goHome => 'Ir al inicio';

  @override
  String get chooseYourRole => 'Elija su rol';

  @override
  String get selectYourRoleToGetStarted => 'Seleccione su rol para comenzar';

  @override
  String get teamLeaderRoleDescription => 'Crear y administrar un equipo';

  @override
  String get teamMemberRoleDescription => 'Unirse a un equipo existente';

  @override
  String get mapsStoredOffline => 'Mapas guardados sin conexión';

  @override
  String get noCachedRegions => 'No hay regiones guardadas';

  @override
  String get downloadRegionFromMapPage =>
      'Descargue una región desde la página del mapa';

  @override
  String get cachedMapsExplanation =>
      'Estos son los mapas guardados temporalmente sin conexión. Se descargan cuando hace zoom en una nueva ubicación en Mapas para que pueda ver el mapa sin conexión a internet. Puede eliminarlos con Limpiar Caché en la configuración para liberar espacio.';

  @override
  String get latestRegion => 'Región más reciente';

  @override
  String tilesProgress(String done, String total) {
    return '$done/$total mosaicos';
  }

  @override
  String get regionCenter => 'Centro';

  @override
  String get boundingBox => 'Área delimitada';

  @override
  String get zoomRange => 'Rango de zoom';

  @override
  String get tiles => 'Mosaicos';

  @override
  String cachedRegionPreview(String coords) {
    return 'Vista previa de la región guardada - Centro: $coords';
  }

  @override
  String get couldNotGetYourLocation =>
      'No se pudo obtener su ubicación actual. Compruebe que el acceso a la ubicación esté permitido.';

  @override
  String get viewOfflineMaps => 'Ver mapas sin conexión';

  @override
  String get mapLoadFailed =>
      'No se pudo cargar el mapa. Por favor, inténtelo de nuevo.';

  @override
  String get loadingMapForYourLocation => 'Cargando el mapa de su ubicación...';

  @override
  String get refreshOfflineRegion => 'Actualizar región sin conexión';

  @override
  String get filterMarkers => 'Filtrar marcadores';

  @override
  String get filterMapMarkers => 'Filtrar marcadores del mapa';

  @override
  String get onboardingWelcomeTitle => 'Bienvenido a Kapok';

  @override
  String get onboardingWelcomeBody =>
      'Coordine la respuesta ante desastres con su equipo. Administre tareas, siga el progreso y responda a emergencias de forma eficiente.';

  @override
  String get onboardingOfflineTitle => 'Funciona totalmente sin conexión';

  @override
  String get onboardingOfflineBody =>
      '¿Sin internet? No hay problema. Cree tareas, administre equipos y coordine la respuesta incluso sin conexión. Todo se sincroniza automáticamente al volver a conectarse.';

  @override
  String get onboardingTeamsTitle => 'Coordinación de equipos';

  @override
  String get onboardingTeamsBody =>
      'Cree equipos con códigos de acceso únicos. Asigne roles, administre miembros y mantenga a todos al tanto de las prioridades y responsabilidades.';

  @override
  String get onboardingTasksTitle => 'Gestión inteligente de tareas';

  @override
  String get onboardingTasksBody =>
      'Cree tareas basadas en la ubicación con prioridades y categorías. Asígnelas a miembros del equipo, siga su estado y véalo todo en un mapa interactivo.';

  @override
  String get dataMayBeOutdated =>
      'Los datos pueden estar desactualizados: la última sincronización fue hace más de 30 min';

  @override
  String get anyDate => 'Cualquier fecha';

  @override
  String get filterByDateCreated => 'Filtrar por fecha de creación';

  @override
  String get customRange => 'Rango personalizado';

  @override
  String timeInStatusShort(String time) {
    return '$time en este estado';
  }

  @override
  String get onlyLeadersCanCreateTeams =>
      'Solo los líderes de equipo y los administradores pueden crear equipos';

  @override
  String get teamCreatedTitle => '¡Equipo creado con éxito!';

  @override
  String teamNameValue(String name) {
    return 'Nombre del equipo: $name';
  }

  @override
  String get shareCodeWithYourTeamMembers =>
      'Comparta este código con los miembros de su equipo';

  @override
  String get teamUpdatedSuccessfully => 'Equipo actualizado con éxito';

  @override
  String get adminsHaveAccessToAllTeams =>
      'Los administradores tienen acceso a todos los equipos';

  @override
  String clearCacheConfirmBody(String size) {
    return 'Esto borrará aproximadamente $size KB de datos guardados en el dispositivo (tareas, equipos, filtros). Se conservan su idioma y tema. Deberá sincronizar de nuevo después.';
  }

  @override
  String get clearCacheFailed =>
      'No se pudieron borrar los datos guardados. Por favor, inténtelo de nuevo.';

  @override
  String get deleteTaskConfirm =>
      '¿Está seguro de que desea eliminar esta tarea? Esta acción no se puede deshacer.';

  @override
  String get helpEditTaskTip =>
      'Toque el icono del lápiz para editar el nombre, la descripción, la prioridad y más.';

  @override
  String get helpShareTaskTip =>
      'Use el botón de compartir para enviar los detalles de la tarea a otras personas.';

  @override
  String get helpDeleteTaskTip =>
      'Toque el icono de la papelera para eliminar esta tarea de forma permanente.';

  @override
  String get completing => 'Completar';

  @override
  String get helpCompletingTaskTip =>
      'Cambie el estado a \"Completada\" con el menú de estado y guarde para marcar la tarea como terminada.';

  @override
  String get shareTask => 'Compartir tarea';

  @override
  String get pleaseEnterATitle => 'Por favor, ingrese un título';

  @override
  String timeInStatusNamed(String status) {
    return 'Tiempo en $status';
  }

  @override
  String get unknownDate => 'Fecha desconocida';

  @override
  String get locationServicesDisabled =>
      'Los servicios de ubicación están desactivados';

  @override
  String get locationPermissionDeniedPermanently =>
      'Permiso de ubicación denegado de forma permanente';

  @override
  String get couldNotGetCurrentLocation =>
      'No se pudo obtener la ubicación actual';

  @override
  String usingDefaultLocation(String reason) {
    return '$reason. Se usará la ubicación predeterminada.';
  }

  @override
  String locationSet(String location) {
    return 'Ubicación establecida: $location';
  }

  @override
  String get enterAddressOrSelectOnMap =>
      'Ingrese una dirección o seleccione una ubicación en el mapa';

  @override
  String get addressNotFound =>
      'No se encontró esa dirección. Revísela e inténtelo de nuevo.';

  @override
  String get helpTaskNameTitle => 'Nombre y descripción de la tarea';

  @override
  String get helpTaskNameTip =>
      'Dé a la tarea un nombre claro (3–100 caracteres) y una descripción opcional.';

  @override
  String get helpPriorityTip =>
      'Elija prioridad Baja, Media o Alta para que el equipo sepa qué atender primero.';

  @override
  String get helpLocationTip =>
      'Toque el mapa o use el botón de ubicación para fijar la tarea en un lugar concreto.';

  @override
  String get assignment => 'Asignación';

  @override
  String get helpAssignmentTip =>
      'Asigne la tarea a un miembro del equipo o déjela sin asignar para que cualquiera la tome.';

  @override
  String taskCreatedNamed(String title) {
    return 'Tarea \"$title\" creada con éxito';
  }

  @override
  String get fetchingCurrentLocation => 'Obteniendo la ubicación actual...';

  @override
  String get tapMapToSelectLocation =>
      'Toque el mapa para seleccionar la ubicación de su tarea';

  @override
  String get pleaseEnterATaskTitle =>
      'Por favor, ingrese el título de la tarea';

  @override
  String get titleTooLong => 'El título debe tener 100 caracteres o menos';

  @override
  String get enterTaskDescriptionOptional =>
      'Ingrese la descripción de la tarea (opcional)';

  @override
  String get descriptionTooLong =>
      'La descripción debe tener 500 caracteres o menos';

  @override
  String get addressOrCoordinates => 'Dirección o coordenadas';

  @override
  String get searchAddress => 'Buscar dirección';

  @override
  String get teamRequired => 'Equipo *';

  @override
  String get selectATeam => 'Seleccione un equipo';

  @override
  String get pleaseSelectATeam => 'Por favor, seleccione un equipo';

  @override
  String get selectTeamFirstToAssign =>
      'Seleccione primero un equipo para asignar la tarea';

  @override
  String get selectATeamMember => 'Seleccione un miembro del equipo';

  @override
  String get selectLocationOnMapOrAddress =>
      'Seleccione una ubicación en el mapa o ingrese una dirección';

  @override
  String get teamDeletedSuccessfully => 'Equipo eliminado con éxito';

  @override
  String get shareThisCodeWithTeamMembers =>
      'Comparta este código con los miembros del equipo';

  @override
  String joinMyTeamMessage(String code) {
    return '¡Únase a mi equipo en Kapok! Código del equipo: $code';
  }

  @override
  String get noMembersFound => 'No se encontraron miembros';

  @override
  String get loadMembersFailed =>
      'No se pudieron cargar los miembros del equipo. Por favor, inténtelo de nuevo.';

  @override
  String get leadsThisTeam => 'Lidera este equipo';

  @override
  String assignedTasksCount(String count) {
    return 'Tareas asignadas ($count)';
  }

  @override
  String get noAssignedTasks => 'No hay tareas asignadas';

  @override
  String get noTasksYetCreateOne =>
      'Aún no hay tareas. ¡Cree una para comenzar!';

  @override
  String get loadTasksFailed =>
      'No se pudieron cargar las tareas. Por favor, inténtelo de nuevo.';

  @override
  String memberWillBeRemovedFrom(String name, String team) {
    return '$name será eliminado de $team.';
  }

  @override
  String memberRemovedFromTeam(String name) {
    return '$name fue eliminado del equipo';
  }

  @override
  String get deleteTeamConfirm =>
      '¿Está seguro de que desea eliminar este equipo de forma permanente? Esta acción no se puede deshacer. Todos los miembros serán retirados del equipo.';

  @override
  String get deletingTeam => 'Eliminando equipo...';

  @override
  String leaveTeamConfirm(String team) {
    return '¿Está seguro de que desea salir de $team? Las tareas que tenga asignadas en este equipo quedarán sin asignar.';
  }

  @override
  String youHaveLeftTeam(String team) {
    return 'Ha salido de $team';
  }

  @override
  String get startupFailedTitle => 'Kapok no pudo iniciarse';

  @override
  String get startupFailedBody =>
      'Revisa tu conexión a internet e inténtalo de nuevo. Si sigue ocurriendo, contacta con soporte.';

  @override
  String failedChangesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios no se pudieron subir',
      one: '1 cambio no se pudo subir',
    );
    return '$_temp0';
  }

  @override
  String get failedChangesBody =>
      'El servidor rechazó estos cambios. Quizá ya no tengas acceso o el equipo esté cerrado. Inténtalo de nuevo o descártalos para usar la versión del servidor.';

  @override
  String get failedChangeOther => 'Otro cambio';

  @override
  String get discard => 'Descartar';

  @override
  String get offlineMapsNotOnWeb =>
      'Los mapas sin conexión no están disponibles en la versión web. Usa la app de Kapok en iOS o Android para guardar mapas en tu dispositivo.';

  @override
  String get errorUnknown => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get errorOffline => 'Necesitas conexión a internet para hacer esto.';

  @override
  String get errorNetwork =>
      'Error de red. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get errorPermissionDenied => 'No tienes permiso para hacer esto.';

  @override
  String get errorEmailNotRegistered =>
      'Este correo no está registrado. Regístrate primero.';

  @override
  String get errorWrongPassword => 'Contraseña incorrecta. Inténtalo de nuevo.';

  @override
  String get errorInvalidCredentials =>
      'Correo o contraseña no válidos. Revisa tus datos e inténtalo de nuevo.';

  @override
  String get errorInvalidEmail =>
      'El formato del correo electrónico no es válido.';

  @override
  String get errorUserDisabled => 'Esta cuenta ha sido deshabilitada.';

  @override
  String get errorTooManyRequests =>
      'Demasiados intentos fallidos. Inténtalo más tarde.';

  @override
  String get errorSignInNotAllowed =>
      'No se permite iniciar sesión. Contacta con soporte.';

  @override
  String get errorEmailInUse =>
      'Este correo ya está registrado. Inicia sesión.';

  @override
  String get errorWeakPassword =>
      'La contraseña es demasiado débil. Usa una más segura.';

  @override
  String get errorSignUpsDisabled =>
      'Los registros nuevos están deshabilitados por ahora. Contacta con soporte.';

  @override
  String get errorRecentLoginRequired =>
      'Cierra sesión, vuelve a iniciarla e inténtalo de nuevo.';

  @override
  String get errorNotSignedIn => 'No has iniciado sesión.';

  @override
  String get errorSignInFailed =>
      'No se pudo iniciar sesión. Inténtalo de nuevo.';

  @override
  String get errorSignUpFailed =>
      'No se pudo crear la cuenta. Inténtalo de nuevo.';

  @override
  String get errorSignOutFailed =>
      'No se pudo cerrar sesión. Inténtalo de nuevo.';

  @override
  String get errorPasswordResetFailed =>
      'No se pudo enviar el correo para restablecer la contraseña.';

  @override
  String get errorProfileUpdateFailed =>
      'No se pudo actualizar el perfil. Inténtalo de nuevo.';

  @override
  String get errorRoleChangeNotAllowed =>
      'Esta cuenta no puede cambiar su rol aquí.';

  @override
  String get errorRoleChangeFailed =>
      'No se pudo cambiar el rol. Inténtalo de nuevo.';

  @override
  String get errorLeadsTeamCannotStepDown =>
      'Lideras un equipo activo. Transfiere el liderazgo a otro miembro desde la página del equipo antes de cambiar a miembro del equipo.';

  @override
  String get errorLeadsTeamCannotDelete =>
      'Lideras uno o más equipos activos. Transfiere el liderazgo a otro líder de equipo, o cierra el equipo, antes de eliminar tu cuenta.';

  @override
  String get errorAccountHasNoEmail =>
      'Esta cuenta no tiene correo electrónico, así que no se puede verificar para eliminarla.';

  @override
  String get errorDeleteAccountFailed =>
      'No se pudo eliminar la cuenta. Inténtalo de nuevo.';

  @override
  String get errorTeamNotFound => 'Equipo no encontrado.';

  @override
  String get errorInvalidTeamCode =>
      'Código de equipo no válido. Revísalo e inténtalo de nuevo.';

  @override
  String get errorAlreadyTeamMember => 'Ya eres miembro de este equipo.';

  @override
  String get errorTeamNotJoinable =>
      'No se pudo unir a este equipo. Puede estar cerrado o lleno.';

  @override
  String get errorJoinTeamFailed =>
      'No se pudo unir al equipo. Inténtalo de nuevo.';

  @override
  String get errorCreateTeamFailed =>
      'No se pudo crear el equipo. Inténtalo de nuevo.';

  @override
  String get errorLoadTeamsFailed =>
      'No se pudieron cargar los equipos. Inténtalo de nuevo.';

  @override
  String get errorUpdateTeamFailed =>
      'No se pudo actualizar el equipo. Inténtalo de nuevo.';

  @override
  String get errorLeaveTeamFailed =>
      'No se pudo salir del equipo. Inténtalo de nuevo.';

  @override
  String get errorLeaderCannotLeave =>
      'El líder no puede salir del equipo. Transfiere el liderazgo primero.';

  @override
  String get errorNotTeamMember => 'Este usuario no es miembro del equipo.';

  @override
  String get errorLeaderOnly => 'Solo el líder del equipo puede hacer esto.';

  @override
  String get errorLeaderOrAdminOnly =>
      'Solo el líder del equipo o un administrador puede hacer esto.';

  @override
  String get errorCloseTeamFailed =>
      'No se pudo cerrar el equipo. Inténtalo de nuevo.';

  @override
  String get errorDeleteTeamFailed =>
      'No se pudo eliminar el equipo. Inténtalo de nuevo.';

  @override
  String get errorLoadMembersFailed =>
      'No se pudieron cargar los miembros del equipo. Inténtalo de nuevo.';

  @override
  String get errorCannotRemoveLeader =>
      'No se puede quitar al líder del equipo. Transfiere el liderazgo primero.';

  @override
  String get errorRemoveMemberFailed =>
      'No se pudo quitar al miembro. Inténtalo de nuevo.';

  @override
  String get errorChangeProfessionFailed =>
      'No se pudo cambiar la profesión. Inténtalo de nuevo.';

  @override
  String get errorNewLeaderNotEligible =>
      'Solo los miembros con una cuenta de Líder de Equipo pueden ser líderes.';

  @override
  String get errorTransferFailed =>
      'No se pudo transferir el liderazgo. Inténtalo de nuevo.';

  @override
  String get errorTaskTitleRequired => 'El título de la tarea es obligatorio.';

  @override
  String get errorTaskTeamRequired => 'La tarea debe asignarse a un equipo.';

  @override
  String get errorTaskCreateDenied =>
      'No puedes crear tareas en este equipo. Puede estar cerrado, o quizá ya no seas miembro.';

  @override
  String get errorCreateTaskFailed =>
      'No se pudo crear la tarea. Inténtalo de nuevo.';

  @override
  String get errorTaskNotFound => 'Tarea no encontrada.';

  @override
  String get errorLoadTasksFailed =>
      'No se pudieron cargar las tareas. Inténtalo de nuevo.';

  @override
  String get errorUpdateTaskFailed =>
      'No se pudo actualizar la tarea. Inténtalo de nuevo.';

  @override
  String get errorTaskEditDenied => 'No tienes permiso para editar esta tarea.';

  @override
  String get errorStatusChangeNotAllowed =>
      'Solo los líderes de equipo y los administradores pueden saltar pasos o revertir el estado de una tarea.';

  @override
  String get errorDeleteTaskFailed =>
      'No se pudo eliminar la tarea. Inténtalo de nuevo.';

  @override
  String get locationTurnedOff =>
      'La ubicación está desactivada en Configuración';

  @override
  String get allowLocationInPhoneSettings =>
      'Primero permite el acceso a la ubicación para Kapok en los ajustes del teléfono';
}
