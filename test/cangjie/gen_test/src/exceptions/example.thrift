namespace cangjie gen_test.exceptions

/**
 * Categories of errors returned by services.
 */
enum ErrorCategory {
  VALIDATION   = 1,
  AUTHENTICATION = 2,
  AUTHORIZATION  = 3,
  NOT_FOUND    = 4,
  RATE_LIMIT   = 5,
  INTERNAL     = 6,
  DEPENDENCY   = 7
}

/**
 * Context about where an error happened.
 */
struct RequestContext {
  /** Name of the service returning the error. */
  1: required string serviceName,
  /** Name of the operation (e.g. HTTP method + path or RPC method). */
  2: required string operation,
  /** Optional endpoint or route that was invoked. */
  3: optional string endpoint,
  /** Request headers snapshot (selected). */
  4: optional map<string, string> headers
}

/**
 * Comprehensive, real-world service error carrying structured diagnostics.
 * Demonstrates all base, enum, uuid, binary, struct and container types
 * in required/optional combinations.
 */
exception ServiceError {
  // Booleans
  1:  required bool     retryable,
  2:  optional bool     maybeRetryable,

  // Small integers
  3:  required i8       severity,
  4:  optional i8       severityHint,

  5:  required i16      shardId,
  6:  optional i16      shardHint,

  // Standard integers
  7:  required i32      errorCode,
  8:  optional i32      httpStatus,

  9:  required i64      timestampMs,
  10: optional i64      retryAfterMs,

  // Floating point
  11: required double   loadFactor,
  12: optional double   suggestedBackoff,

  // Text / binary
  13: required string   message,
  14: optional string   details,
  15: required binary   diagnosticDump,
  16: optional binary   debugSnapshot,

  // UUIDs
  17: required uuid     correlationId,
  18: optional uuid     requestId,

  // Enums
  19: required ErrorCategory       category,
  20: optional ErrorCategory       preferredCategory,

  // Structs
  21: required RequestContext      context,
  22: optional RequestContext      lastSuccessfulContext,

  // Collections (primitives)
  23: required list<i32>           relatedErrorIds,
  24: optional list<i32>           hintedErrorIds,
  25: required set<string>         tags,
  26: optional set<string>         labels,
  27: required map<string, i32>    metrics,
  28: optional map<string, i32>    extraMetrics,

  // Collections (structs/enums)
  29: required list<RequestContext>   callChain,
  30: optional list<RequestContext>   plannedChain,
  31: required set<ErrorCategory>     observedCategories,
  32: optional set<ErrorCategory>     expectedCategories,
  33: required map<string, RequestContext> endpointContext,
  34: optional map<string, RequestContext> alternateEndpointContext,
  35: required map<ErrorCategory, i32>     categoryToCount,
  36: optional map<ErrorCategory, i32>     historicalCategoryCount
}

/**
 * Kept for minimal/empty case coverage.
 */
exception MaintenanceModeError {}
