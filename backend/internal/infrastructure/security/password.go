package security

import (
	"crypto/rand"
	"crypto/subtle"
	"encoding/base64"
	"fmt"
	"strconv"
	"strings"

	"golang.org/x/crypto/argon2"
)

const (
	argonMemory      = 64 * 1024
	argonIterations  = 3
	argonParallelism = 2
	argonKeyLength   = 32
	argonSaltLength  = 16
)

type Argon2idPasswordHasher struct{}

func (Argon2idPasswordHasher) Hash(password string) (string, error) {
	salt := make([]byte, argonSaltLength)
	if _, err := rand.Read(salt); err != nil {
		return "", fmt.Errorf("generate password salt: %w", err)
	}
	hash := argon2.IDKey([]byte(password), salt, argonIterations, argonMemory, argonParallelism, argonKeyLength)

	return fmt.Sprintf(
		"$argon2id$v=19$m=%d,t=%d,p=%d$%s$%s",
		argonMemory,
		argonIterations,
		argonParallelism,
		base64.RawStdEncoding.EncodeToString(salt),
		base64.RawStdEncoding.EncodeToString(hash),
	), nil
}

func (Argon2idPasswordHasher) Compare(password, encoded string) error {
	parts := strings.Split(encoded, "$")
	if len(parts) != 6 || parts[1] != "argon2id" || parts[2] != "v=19" {
		return fmt.Errorf("invalid encoded password hash")
	}

	parameters := make(map[string]uint32, 3)
	for _, parameter := range strings.Split(parts[3], ",") {
		keyValue := strings.SplitN(parameter, "=", 2)
		if len(keyValue) != 2 {
			return fmt.Errorf("invalid Argon2id parameters")
		}
		value, err := strconv.ParseUint(keyValue[1], 10, 32)
		if err != nil {
			return fmt.Errorf("invalid Argon2id parameter %q: %w", keyValue[0], err)
		}
		parameters[keyValue[0]] = uint32(value)
	}

	memory, hasMemory := parameters["m"]
	iterations, hasIterations := parameters["t"]
	parallelism, hasParallelism := parameters["p"]
	if !hasMemory || !hasIterations || !hasParallelism ||
		memory < 8*parallelism || memory > 256*1024 ||
		iterations == 0 || iterations > 10 || parallelism == 0 || parallelism > 16 {
		return fmt.Errorf("invalid Argon2id parameters")
	}

	salt, err := base64.RawStdEncoding.DecodeString(parts[4])
	if err != nil || len(salt) < 8 || len(salt) > 64 {
		return fmt.Errorf("invalid Argon2id salt")
	}
	expected, err := base64.RawStdEncoding.DecodeString(parts[5])
	if err != nil || len(expected) < 16 || len(expected) > 64 {
		return fmt.Errorf("invalid Argon2id hash")
	}

	actual := argon2.IDKey([]byte(password), salt, iterations, memory, uint8(parallelism), uint32(len(expected)))
	if subtle.ConstantTimeCompare(actual, expected) != 1 {
		return fmt.Errorf("password does not match")
	}
	return nil
}
