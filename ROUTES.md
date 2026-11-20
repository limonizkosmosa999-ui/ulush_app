# Routes and Navigation

Ulush opens on the campaign home as a guest. Tapping the profile button opens the authentication screen; after signing in, the same campaign home is shown with the profile menu enabled.

| Route / Flow | Screen | Description |
|---|---|---|
| `App start` / `Home` | `HomeScreen` | Guest campaign feed, category filters, urgent campaign, recent video reports. |
| `Profile button` | `AuthScreen` | Client sign-in and guest continuation; foundation sign-in is a separate route. |
| `Foundation sign-in` | `FundAuthScreen` | Separate organization account sign-in for the foundation cabinet. |
| `Campaign details` | `FundraiserDetailScreen` | Foundation profile, fundraiser progress, spending plan, next steps, and one-time donation amount. |
| `Payment` | `PaymentScreen` | QR payment screen with a confirmation action and a route to payment failure. |
| `Payment success` / `Payment failure` | `PaymentSuccessScreen` / `PaymentFailureScreen` | Receipt and automatic report notification after successful payment, or retry after a failed payment. |
| `Foundations` | `FoundationsScreen` | Searchable directory of verified foundations and their active campaigns, opened from the profile menu. |
| `Home search` | `HomeHeader` | Inline search expands in the home header and filters campaigns in place. |
| `Notifications` | `NotificationsScreen` | Bottom-sheet modal from the header bell; supports marking items read and opening video reports. |
| `My donations` | `ProfileHistoryScreen` | Donation total, supported campaigns, and filters for pending and published reports. |
| `Video reports` | `VideoReportsScreen` / `VideoReportDetailScreen` | Published reports with fundraiser totals, receipt details, and foundation information. |
| `Profile` | `ProfileScreen` | Profile, settings, donations, and video reports. |
| `Foundation cabinet` | `FundDashboardScreen` | Verified foundation profile, payout balance, collection list, and reports awaiting upload. Only reachable after foundation sign-in. |
| `New fundraiser` | `FundraiserFormScreen` | Beneficiary, purchase list, target, deadline, and payout account. |
| `Fundraiser report` | `FundraiserReportScreen` | YouTube video, spending, receipts, comment, and payout review. |

Guests can browse the home and make one-time donations without creating an account. The foundation demo account is `fund@ulush.kg`; credentials are for local UI testing only. Client demo credentials are not displayed on the client sign-in page. QR payments and accounts are UI prototypes; production payment processing and authentication must be connected to backend services.

Campaign cards on the home screen and in the catalog open the same details screen. Home filters and catalog filters use the campaign category IDs from `MockData`.
