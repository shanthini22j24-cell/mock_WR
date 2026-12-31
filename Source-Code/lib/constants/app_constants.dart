abstract final class AppConstants {
  static const appName = 'Transport Schedule Notebook';
  static const usersStorageKey = 'transport_schedule_notebook.users';
  static const journeysStorageKey = 'transport_schedule_notebook.journeys';
  static const settingsStorageKey = 'transport_schedule_notebook.settings';
  static const favouritesStorageKey = 'transport_schedule_notebook.favourites';
  static const authTokenStorageKey = 'transport_schedule_notebook.auth_token';
  static const authSessionUserIdStorageKey =
      'transport_schedule_notebook.auth.session_user_id';
  static const notificationChannelId = 'journey_reminders';
  static const notificationChannelName = 'Journey reminders';
  static const passwordHashAlgorithmPrefix = r'$argon2id$';
}
