package unit

import (
	"testing"

	"github.com/codilas/protoc-gen-fk-validator/tests/mocks"
)

func TestMockInterfaceImplementation(t *testing.T) {
	// Test that the mocks have the expected getter methods
	post := &mocks.MockPost{
		Id:      1,
		UserId:  100,
		TagIds:  []uint32{1, 2, 3},
		Title:   "Test Post",
		Content: "Test Content",
	}

	// Verify getter methods work
	if post.GetId() != 1 {
		t.Error("GetId() should return 1")
	}
	if post.GetUserId() != 100 {
		t.Error("GetUserId() should return 100")
	}
	if len(post.GetTagIds()) != 3 {
		t.Error("GetTagIds() should return 3 items")
	}
	if post.GetTitle() != "Test Post" {
		t.Error("GetTitle() should return 'Test Post'")
	}
	if post.GetContent() != "Test Content" {
		t.Error("GetContent() should return 'Test Content'")
	}

	comment := &mocks.MockComment{
		Id:      1,
		PostId:  200,
		UserId:  100,
		Content: "Test Comment",
	}

	// Verify getter methods work
	if comment.GetId() != 1 {
		t.Error("GetId() should return 1")
	}
	if comment.GetPostId() != 200 {
		t.Error("GetPostId() should return 200")
	}
	if comment.GetUserId() != 100 {
		t.Error("GetUserId() should return 100")
	}
	if comment.GetContent() != "Test Comment" {
		t.Error("GetContent() should return 'Test Comment'")
	}
}
