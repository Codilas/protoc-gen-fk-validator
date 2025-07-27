package unit

import (
	"testing"

	"github.com/codilas/protoc-gen-fk-validator/fk"

	"google.golang.org/protobuf/proto"
	"google.golang.org/protobuf/types/descriptorpb"
)

func TestForeignKeyExtension(t *testing.T) {
	t.Run("multiple extensions", func(t *testing.T) {
		options := &descriptorpb.FieldOptions{}

		testCases := []string{
			"users",
			"posts",
			"comments",
			"tags",
		}

		for _, relation := range testCases {
			proto.SetExtension(options, fk.E_ForeignKey, relation)
			value := proto.GetExtension(options, fk.E_ForeignKey)

			if value == nil {
				t.Errorf("Failed to get extension for relation: %s", relation)
				continue
			}

			extValue, ok := value.(string)
			if !ok {
				t.Errorf("Extension value is not string for relation: %s", relation)
				continue
			}

			if extValue != relation {
				t.Errorf("Expected relation '%s', got '%s'", relation, extValue)
			}
		}
	})

	t.Run("empty extension", func(t *testing.T) {
		options := &descriptorpb.FieldOptions{}

		proto.SetExtension(options, fk.E_ForeignKey, "")
		value := proto.GetExtension(options, fk.E_ForeignKey)

		if value == nil {
			t.Fatal("Failed to get empty extension")
		}

		extValue, ok := value.(string)
		if !ok {
			t.Fatal("Extension value is not string for empty value")
		}

		if extValue != "" {
			t.Errorf("Expected empty string, got '%s'", extValue)
		}
	})
}
