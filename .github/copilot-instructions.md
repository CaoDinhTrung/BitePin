# BitePin Project - Global Context

BitePin is a two-sided location-based discovery platform (F&B, street carts, spa, barber, nail, etc.) with two roles: **Merchant** and **Customer**.

- **Merchant:** Auth via Gmail/Facebook/Phone OTP. Mandatory KYC onboarding (Full Name, Gender, Birth Year, Permanent Address) before dashboard access. Max **3 stores** per merchant. Store includes dual address (before/after administrative merger), GPS (lat/lng), phone, menu/services, photos, **max 1 video**, and optional certificates (VSATTP, Michelin, Halal).
- **Customer:** Auth via Gmail/Facebook/Phone OTP. Discovers stores on **Mapbox** via custom markers with smooth zoom + bottom sheet details + merchant profile + certificates. Micro-radius filter: `<1km`, `2km`, `4km`, `6km`, `8km`, `10km`.
- **Theme:** Material 3 Light/Dark. Brand Red `#E22A28` (Light) / `#FF5449` (Dark), Charcoal `#181A20`, Verified Green `#16A34A`, Michelin Gold `#D97706`.
- **Global Rule:** Never hardcode secrets/tokens (use `.env`). Do NOT generate test files unless explicitly requested to conserve tokens.
