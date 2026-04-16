# Firestore Backend Setup (No Separate API)

Last updated: 2026-04-16

Purpose: Run the app with Cloud Firestore as the full backend data layer (no custom REST API required).

## 1) Run Mode

Use Firebase auth + Firestore backend mode:

```bash
flutter run -d 00055348S000138 \
  --dart-define=AUTH_PROVIDER=firebase \
  --dart-define=USE_MOCK_BACKEND=false \
  --dart-define=FIREBASE_EMAIL_LINK_URL=https://farmlink-auth.page.link/login \
  --dart-define=ANDROID_PACKAGE_NAME=com.example.mad_mini_project \
  --dart-define=IOS_BUNDLE_ID=com.example.madMiniProject \
  --dart-define=DEFAULT_PHONE_COUNTRY_CODE=+94
```

Notes:
- `API_BASE_URL` is optional in this mode because data reads/writes go directly to Firestore.
- Keep `google-services.json` in `android/app/` and `GoogleService-Info.plist` in `ios/Runner/`.

## 2) Firebase Console Prerequisites

1. Enable Authentication providers you use:
- Email/Password
- Phone
- Google
- Apple (if needed)

2. Enable Firestore Database (Native mode).

3. Enable Firebase Storage (used by product image upload flow).

4. Verify app package IDs match project settings:
- Android package: `com.example.mad_mini_project`
- iOS bundle: `com.example.madMiniProject`

## 3) Firestore Collections Used By App

The app will read/write these collections in Firestore mode.

### Auth/Profile base
- `users/{uid}`
  - `uid`, `fullName`, `email`, `phone`, `phoneNormalized`, `location`, `role`, `farmName`, `provider`, timestamps

### Farmer inventory
- `farmerListings/{listingId}`
  - `ownerUid`, `cropName`, `category`, `description`, `location`, `quantityKg`, `pricePerKg`, `imageUrl`, `isAvailable`, timestamps

### Customer catalog + cart
- `products/{productId}`
  - `name`, `subtitle`, `pricePerUnit`, `unitLabel`, `imageUrl`, `category`, `badge`, `isAvailable`
- `carts/{uid}`
  - `deliveryMethod`, timestamps
- `carts/{uid}/items/{itemId}`
  - `id`, `name`, `seller`, `location`, `imageUrl`, `unitPrice`, `quantity`, `unitLabel`, timestamps

### Customer payment + orders + delivery + profile
- `customerPayments/{paymentId}`
- `customerPayments/{paymentId}` fields include:
  - `uid`, `method`, `mobileNumber`, `status`, `checkoutData`, `createdAt`
- `customerOrders/{uid}/orders/{orderId}`
  - Order docs include both list and detail fields:
  - `orderId`, `orderCode`, `status`, `dateLabel`, `itemName`, `quantityText`, `itemsText`, `location`
  - `deliveryAddress`, `paymentMethod`, `paymentRef`
  - `subtotalAmount`, `deliveryFee`, `discount`, `totalAmount`
  - `items[]` with `name`, `quantityText`, `amountText`, `imageUrl`
- `customerDelivery/{uid}`
  - Delivery doc fields include:
  - `orderCode`, `statusLabel`, `estimatedDeliveryLabel`, `selectedOption`, `destinationAddress`
  - `timeline[]` with `title`, `subtitle`, `state`
  - Optional live map fields: `trackingLat`, `trackingLng`, `destinationLat`, `destinationLng`, `updatedAt`
- `customerProfiles/{uid}`

### Farmer orders + conversations + wallet + profile + support
- `farmerOrders/{uid}/orders/{orderId}`
- `farmerConversations/{uid}/items/{conversationId}`
- `farmerWallet/{uid}`
- `farmerWallet/{uid}/transactions/{txId}`
- `farmerProfiles/{uid}`
- `farmerSupport/config`
  - Required fields: `heading`, `subheading`, `options[]`, `quickActions[]`
- `farmerSupportActions/{actionId}`

## 4) Manual Intervention Steps (You Need To Do)

1. Configure Firestore rules for your environment.
- For initial dev-only testing, temporarily allow authenticated users to read/write relevant collections.
- Then tighten rules by `request.auth.uid` ownership checks per collection.
- A baseline production rules file is available at `firestore.rules` and should be deployed/adjusted per project.

2. Seed product catalog data in `products` collection.
- Add at least 6 product docs with category values: `vegetables`, `fruits`, `grains`.
- Catalog now expects Firestore data and does not provide seeded demo fallback content.

3. Create at least one farmer and one customer account.
- Register through app to auto-create `users/{uid}` profile docs.

4. (Optional but recommended) Seed support config.
- Create `farmerSupport/config` with `heading`, `subheading`, `options[]`, `quickActions[]`.
- If absent, support screen will surface a load error state.

5. Ensure Firestore API and database are enabled in your selected Firebase project.
- If disabled, auth/profile calls can fail with Firestore permission or API-not-enabled errors.

## 5) Minimal Dev Rules Example (Temporary)

Use only during local development. Replace with stricter rules before production.

```text
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

## 6) Validation Checklist

After setup:
1. Login/register works.
2. Farmer can add/edit/toggle/delete listings.
3. Customer can view catalog, add to cart, adjust cart, and submit payment.
4. Customer delivery screen updates from Firestore stream and shows live map when tracking coordinates are present.
5. Farmer wallet/orders/profile/support screens load without mock-only dependency.
6. `flutter analyze` and `flutter test` pass.
