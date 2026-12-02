package response

import (
	"encoding/json"
	"errors"
	"net/http"

	"github.com/bitepin/backend/pkg/apperror"
)

// APIResponse is the only HTTP response envelope used by BitePin.
type APIResponse struct {
	Success bool        `json:"success"`
	Code    string      `json:"code"`
	Message string      `json:"message"`
	Data    interface{} `json:"data"`
	Meta    interface{} `json:"meta"`
	Error   interface{} `json:"error"`
}

func write(w http.ResponseWriter, status int, body APIResponse) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(body)
}

func WriteSuccess(w http.ResponseWriter, data interface{}, message string) {
	write(w, http.StatusOK, APIResponse{Success: true, Code: "SUCCESS", Message: message, Data: data, Meta: nil, Error: nil})
}

func WriteCreated(w http.ResponseWriter, data interface{}, message string) {
	write(w, http.StatusCreated, APIResponse{Success: true, Code: "CREATED", Message: message, Data: data, Meta: nil, Error: nil})
}

func WritePaginated(w http.ResponseWriter, data interface{}, meta interface{}, message string) {
	write(w, http.StatusOK, APIResponse{Success: true, Code: "SUCCESS", Message: message, Data: data, Meta: meta, Error: nil})
}

func WriteError(w http.ResponseWriter, err error) {
	var appErr *apperror.AppError
	if !errors.As(err, &appErr) {
		appErr = apperror.NewInternal("Internal server error", err)
	}

	status := appErr.HTTPStatus
	if status == 0 {
		status = http.StatusInternalServerError
	}
	write(w, status, APIResponse{
		Success: false,
		Code:    appErr.Code,
		Message: appErr.Message,
		Data:    nil,
		Meta:    nil,
		Error: map[string]interface{}{
			"code":    appErr.Code,
			"message": appErr.Message,
		},
	})
}
