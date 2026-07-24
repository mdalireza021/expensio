enum NotificationType {
  information,
  promotion,
  reminder,
  expenseReminder,
  backupReminder,
  general,
  customData;

  String get value {
    switch (this) {
      case NotificationType.information:
        return 'information';
      case NotificationType.promotion:
        return 'promotion';
      case NotificationType.reminder:
        return 'reminder';
      case NotificationType.expenseReminder:
        return 'expenseReminder';
      case NotificationType.backupReminder:
        return 'backupReminder';
      case NotificationType.general:
        return 'general';
      case NotificationType.customData:
        return 'customData';
    }
  }

  static NotificationType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'information':
        return NotificationType.information;
      case 'promotion':
        return NotificationType.promotion;
      case 'reminder':
        return NotificationType.reminder;
      case 'expensereminder':
      case 'expense_reminder':
        return NotificationType.expenseReminder;
      case 'backupreminder':
      case 'backup_reminder':
        return NotificationType.backupReminder;
      case 'customdata':
      case 'custom_data':
        return NotificationType.customData;
      case 'general':
      default:
        return NotificationType.general;
    }
  }
}
