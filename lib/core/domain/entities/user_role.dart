enum UserRole {
  kid('kid'),

  viewerServant('viewer_servant'),

  adminServant('admin_servant');

  const UserRole(this.wireValue);

  final String wireValue;

  static UserRole fromWire(String wire) => switch (wire) {
    'kid' => UserRole.kid,
    'viewer_servant' => UserRole.viewerServant,
    'admin_servant' => UserRole.adminServant,
    _ => UserRole.kid,
  };

  static Set<UserCapability> grantsFor(UserRole role) => switch (role) {
    UserRole.kid => const <UserCapability>{
      UserCapability.readOwnReading,
      UserCapability.submitQuiz,
      UserCapability.viewCohortLeaderboard,
    },
    UserRole.viewerServant => const <UserCapability>{
      UserCapability.readOwnReading,
      UserCapability.submitQuiz,
      UserCapability.viewCohortLeaderboard,
      UserCapability.viewServantReport,
    },
    UserRole.adminServant => const <UserCapability>{
      UserCapability.readOwnReading,
      UserCapability.submitQuiz,
      UserCapability.viewCohortLeaderboard,
      UserCapability.viewServantReport,
      UserCapability.scheduleReading,
      UserCapability.manageQuestions,
    },
  };
}

enum UserCapability {
  readOwnReading,

  submitQuiz,

  viewCohortLeaderboard,

  viewServantReport,

  scheduleReading,

  manageQuestions,
}
