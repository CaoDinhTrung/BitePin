package validator

import (
	"errors"
	"fmt"
	"strings"

	"github.com/go-playground/validator/v10"
)

type Validator struct{ validate *validator.Validate }

func New() *Validator { return &Validator{validate: validator.New()} }

// Validate returns a field-to-friendly-message map, or nil when valid.
func (v *Validator) Validate(value interface{}) map[string]string {
	err := v.validate.Struct(value)
	if err == nil {
		return nil
	}

	var validationErrors validator.ValidationErrors
	if !errors.As(err, &validationErrors) {
		return map[string]string{"_error": err.Error()}
	}

	problems := make(map[string]string, len(validationErrors))
	for _, fieldError := range validationErrors {
		name := strings.ToLower(fieldError.Field())
		problems[name] = friendlyMessage(fieldError)
	}
	return problems
}

func friendlyMessage(fieldError validator.FieldError) string {
	switch fieldError.Tag() {
	case "required":
		return "is required"
	case "email":
		return "must be a valid email address"
	case "min":
		return fmt.Sprintf("must have at least %s characters", fieldError.Param())
	case "max":
		return fmt.Sprintf("must have at most %s characters", fieldError.Param())
	case "e164":
		return "must be a valid phone number"
	default:
		return "is invalid"
	}
}
