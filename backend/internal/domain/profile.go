package domain

import "context"

type Badge struct {
	Code        string `json:"code"`
	Name        string `json:"name"`
	Description string `json:"description"`
	IconURL     string `json:"icon_url"`
	AwardedAt   string `json:"awarded_at"`
}
type Profile struct {
	ID        string  `json:"id"`
	Email     string  `json:"email"`
	FullName  string  `json:"full_name"`
	Role      Role    `json:"role"`
	AvatarURL string  `json:"avatar_url"`
	CoverURL  string  `json:"cover_url"`
	Stores    []Store `json:"stores,omitempty"`
	Badges    []Badge `json:"badges,omitempty"`
}
type ProfileUpdate struct {
	FullName  *string
	AvatarURL *string
	CoverURL  *string
}
type ProfileRepository interface {
	GetProfile(context.Context, string) (*Profile, error)
	UpdateProfile(context.Context, string, ProfileUpdate) (*Profile, error)
	ListBadges(context.Context, string) ([]Badge, error)
}
