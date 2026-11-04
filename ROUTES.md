# Routes and Navigation

Ulush opens on the demo authentication screen. After signing in, the campaign home is shown; details and profile destinations are pushed onto the navigation stack.

| Route / Flow | Screen | Description |
|---|---|---|
| `App start` | `AuthScreen` | Demo sign-in, guest access, and unavailable foundation registration flow. |
| `Home` | `HomeScreen` | Foundation campaigns, category filters, urgent campaign, recent video reports. |
| `Campaign details` | `FundraiserDetailScreen` | Foundation profile, fundraiser progress, spending plan, next steps, and one-time donation amount. |
| `Payment` | `PaymentScreen` | Payment method, optional bank commission, and confirmation. |
| `Payment success` | `PaymentSuccessScreen` | Payment summary, receipt, video report reminder, and return to campaigns. |
| `Foundations` | `FoundationsScreen` | Searchable directory of verified foundations and their active campaigns, opened from the profile menu. |
| `Home search` | `HomeHeader` | Inline search expands in the home header and filters campaigns in place. |
| `Notifications` | `NotificationsScreen` | Bottom-sheet modal from the header bell; supports marking items read and opening video reports. |
| `My donations` | `ProfileHistoryScreen` | Donation total, supported campaigns, and filters for pending and published reports. |
| `Video reports` | `VideoReportsScreen` / `VideoReportDetailScreen` | Published reports with fundraiser totals, receipt details, and foundation information. |
| `Profile` | `ProfileScreen` | Profile, settings, donations, and video reports. |

The demo account is `demo@ulush.kg` / `ulush123`. Guests can enter the home and make one-time donations without creating an account. Signing out clears the navigation stack and returns to `AuthScreen`.

Campaign cards on the home screen and in the catalog open the same details screen. Home filters and catalog filters use the campaign category IDs from `MockData`.
