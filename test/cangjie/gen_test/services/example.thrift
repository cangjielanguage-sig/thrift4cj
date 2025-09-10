namespace cangjie gen_test.services

enum Role {
  ADMIN = 1,
  USER = 2
}

struct Profile {
  1: required i32 id,
  2: required string name,
  3: optional Role role,
  4: optional list<i32> scores,
  5: optional map<string, string> attributes
}

exception ServiceError {
  1: i32 code,
  2: string message
}

service UserService {
  void ping(),

  i32 createProfile(1: Profile p),

  Profile getProfile(1: i32 id),

  bool updateProfile(1: i32 id, 2: Profile p) throws (1: ServiceError err),

  void logActivity(1: i32 id, 2: list<i32> points, 3: map<string,string> meta),

  uuid linkUser(1: i32 id, 2: uuid correlationId),

  void uploadAvatar(1: i32 id, 2: binary image),

  list<uuid> listSessionIds(1: i32 id),

  map<string, uuid> getUserKeys(1: i32 id),

  set<uuid> invalidateSessions(1: set<uuid> sessionIds),

  double computeScore(1: list<double> marks),

  oneway void notify(1: i32 id)
}
