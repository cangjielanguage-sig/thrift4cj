namespace * typedef_ns

typedef uuid UserId
typedef string Tag
typedef double Score
typedef i8 Flag

typedef list<UserId> CollaboratorIds
typedef map<Tag, Score> TagScores
typedef set<Flag> Flags

struct DocumentMetadata {
  1: UserId id,
  2: string title,
  3: Flag priority,
  4: CollaboratorIds collaborators,
  5: TagScores scores,
  6: Flags flags
}

typedef list<DocumentMetadata> DocumentList

struct DocumentCatalog {
  1: DocumentList documents
}
