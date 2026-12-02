package apperror

import "net/http"

// AppError is the single application error type used across all layers.
type AppError struct {
	Code       string `json:"code"`
	Message    string `json:"message"`
	HTTPStatus int    `json:"-"`
	Err        error  `json:"-"`
}

func (e *AppError) Error() string {
	if e == nil {
		return ""
	}
	if e.Err != nil {
		return e.Message + ": " + e.Err.Error()
	}
	return e.Message
}

func (e *AppError) Unwrap() error { return e.Err }

func newError(code, message string, status int, err error) *AppError {
	return &AppError{Code: code, Message: message, HTTPStatus: status, Err: err}
}

func NewBadRequest(message string, err error) *AppError {
	return newError("BAD_REQUEST", message, http.StatusBadRequest, err)
}

func NewUnauthorized(message string, err error) *AppError {
	return newError("UNAUTHORIZED", message, http.StatusUnauthorized, err)
}

func NewForbidden(message string, err error) *AppError {
	return newError("FORBIDDEN", message, http.StatusForbidden, err)
}

func NewNotFound(message string, err error) *AppError {
	return newError("NOT_FOUND", message, http.StatusNotFound, err)
}

func NewConflict(message string, err error) *AppError {
	return newError("CONFLICT", message, http.StatusConflict, err)
}

func NewInternal(message string, err error) *AppError {
	return newError("INTERNAL_ERROR", message, http.StatusInternalServerError, err)
}

func NewTooManyRequests(message string, err error) *AppError {
	return newError("TOO_MANY_REQUESTS", message, http.StatusTooManyRequests, err)
}
