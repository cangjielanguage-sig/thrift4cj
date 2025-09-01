namespace * constants_example

// Enum for testing enum constants
enum Status {
  PENDING = 1,
  ACTIVE = 2,
  INACTIVE = 3,
  SUSPENDED = 4
}

// Basic type constants
const bool FEATURE_ENABLED = true
const i8 TINY_NUMBER = 127
const i16 SMALL_NUMBER = 32767
const i32 MAX_USERS = 100
const i64 BIG_NUMBER = 9223372036854775807
const double PI = 3.14159265359
const string APP_NAME = "CalculatorService"
const binary SECRET_KEY = "secretkey123"

// Enum constants
const Status DEFAULT_STATUS = Status.ACTIVE

// Collection constants
const list<i32> LUCKY_NUMBERS = [7, 13, 21, 42]
const list<string> SUPPORTED_LANGUAGES = ["English", "Chinese", "Japanese"]
const set<string> VALID_EXTENSIONS = ["jpg", "png", "gif", "webp"]
const set<i32> PRIME_NUMBERS = [2, 3, 5, 7, 11, 13]

// Map constants
const map<string, i32> ERROR_CODES = {
  "SUCCESS": 0,
  "NOT_FOUND": 404,
  "SERVER_ERROR": 500,
  "UNAUTHORIZED": 401
}
const map<string, string> CONFIG_DEFAULTS = {
  "host": "localhost",
  "port": "8080",
  "protocol": "https",
  "timeout": "30"
}
const map<i32, string> STATUS_MESSAGES = {
  1: "Processing",
  2: "Completed", 
  3: "Failed",
  4: "Cancelled"
}

// Nested collection constants
const list<list<i32>> MATRIX_2D = [[1, 2, 3], [4, 5, 6], [7, 8, 9]]
const map<string, list<string>> GROUPS = {
  "admins": ["alice", "bob"],
  "users": ["charlie", "david", "eve"],
  "guests": ["visitor1", "visitor2"]
}
