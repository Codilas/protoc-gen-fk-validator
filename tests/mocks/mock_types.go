package mocks

// ForeignKeyGetter defines the interface for getting foreign keys
type ForeignKeyGetter interface {
	GetForeignKeysUint32() map[string][]uint32
}

// MockPost represents a mock implementation of a generated Post message
// This is used only for interface testing, not for testing business logic
type MockPost struct {
	Id      uint32   `protobuf:"varint,1,opt,name=id,proto3" json:"id,omitempty"`
	UserId  uint32   `protobuf:"varint,2,opt,name=user_id,json=userId,proto3" json:"user_id,omitempty"`
	TagIds  []uint32 `protobuf:"varint,3,rep,packed,name=tag_ids,json=tagIds,proto3" json:"tag_ids,omitempty"`
	Title   string   `protobuf:"bytes,4,opt,name=title,proto3" json:"title,omitempty"`
	Content string   `protobuf:"bytes,5,opt,name=content,proto3" json:"content,omitempty"`
}

// GetId returns the post ID
func (m *MockPost) GetId() uint32 {
	return m.Id
}

// GetUserId returns the user ID
func (m *MockPost) GetUserId() uint32 {
	return m.UserId
}

// GetTagIds returns the tag IDs
func (m *MockPost) GetTagIds() []uint32 {
	return m.TagIds
}

// GetTitle returns the post title
func (m *MockPost) GetTitle() string {
	return m.Title
}

// GetContent returns the post content
func (m *MockPost) GetContent() string {
	return m.Content
}

// MockComment represents a mock implementation of a generated Comment message
type MockComment struct {
	Id      uint32 `protobuf:"varint,1,opt,name=id,proto3" json:"id,omitempty"`
	PostId  uint32 `protobuf:"varint,2,opt,name=post_id,json=postId,proto3" json:"post_id,omitempty"`
	UserId  uint32 `protobuf:"varint,3,opt,name=user_id,json=userId,proto3" json:"user_id,omitempty"`
	Content string `protobuf:"bytes,4,opt,name=content,proto3" json:"content,omitempty"`
}

// GetId returns the comment ID
func (m *MockComment) GetId() uint32 {
	return m.Id
}

// GetPostId returns the post ID
func (m *MockComment) GetPostId() uint32 {
	return m.PostId
}

// GetUserId returns the user ID
func (m *MockComment) GetUserId() uint32 {
	return m.UserId
}

// GetContent returns the comment content
func (m *MockComment) GetContent() string {
	return m.Content
}
