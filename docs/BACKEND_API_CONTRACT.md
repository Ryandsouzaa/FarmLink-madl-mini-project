# Backend API Contract (App Integration)

Last updated: 2026-04-16

Purpose: Define exactly which APIs the app uses today and which APIs are required next to make all screens run on real backend data.

## Firestore-First Mode (Current Default Direction)

- If you run with `AUTH_PROVIDER=firebase` and `USE_MOCK_BACKEND=false`, app data now uses Cloud Firestore services directly for inventory, customer modules, and farmer modules.
- In this mode, `API_BASE_URL` is not required for normal in-app data operations.
- This document is still useful as a legacy/optional contract if you later add a separate HTTP backend.

## 1) Base Configuration

- Base URL is read from `API_BASE_URL` dart-define.
- JSON only (`Content-Type: application/json`, `Accept: application/json`).
- App toggles:
  - `AUTH_PROVIDER=remote` for remote auth.
  - `AUTH_PROVIDER=firebase` for Firebase auth.
  - `USE_MOCK_BACKEND=false` to enable remote inventory service.

## 2) APIs Already Wired in Code

These are currently called by app code.

### Auth APIs (Remote Auth Mode)

1. `POST /auth/login`
- Request:
```json
{
  "identifier": "email-or-phone",
  "password": "string"
}
```
- Response accepted as any of:
  - `{ "user": { ... } }`
  - `{ "data": { "user": { ... } } }`
  - direct user object with `email`/`fullName`

2. `POST /auth/otp/request`
- Request:
```json
{
  "identifier": "email-or-phone"
}
```
- Response:
```json
{
  "message": "OTP sent successfully",
  "mode": "code"
}
```
- `mode` accepted values: `code`, `email_link`, `none`.

3. `POST /auth/otp/verify`
- Request:
```json
{
  "identifier": "email-or-phone",
  "otp": "123456"
}
```
- Response user shape same as login.

4. `POST /auth/register`
- Request:
```json
{
  "fullName": "string",
  "email": "string",
  "phone": "string",
  "location": "string",
  "password": "string",
  "role": "consumer-or-farmer",
  "farmName": "optional"
}
```
- Response user shape same as login.

5. `POST /auth/password-reset`
- Request:
```json
{
  "email": "string"
}
```
- 2xx is treated as success.

### Inventory APIs (Remote Inventory)

1. `GET /farmer/listings`
- Response accepted as any of:
  - `{ "listings": [ ... ] }`
  - `{ "data": [ ... ] }`
  - `{ "data": { "listings": [ ... ] } }`

2. `POST /farmer/listings`
- Request:
```json
{
  "cropName": "string",
  "category": "fruits|vegetables|grains|other",
  "description": "string",
  "location": "string",
  "quantityKg": 120,
  "pricePerKg": 250,
  "imageUrl": "string",
  "isAvailable": true
}
```
- Response listing accepted as:
  - `{ "listing": { ... } }`
  - `{ "data": { "listing": { ... } } }`
  - direct listing object

3. `PUT /farmer/listings/{id}`
- Request includes same fields as create plus `id`.
- Response listing shape same as create.

4. `PATCH /farmer/listings/{id}/availability`
- Request:
```json
{
  "isAvailable": false
}
```
- Response listing shape same as create.

5. `DELETE /farmer/listings/{id}`
- 2xx is treated as success.

### Error Response Shape (Recommended)

For non-2xx, app reads first available value in order:
- `message`
- `error`
- first item in `errors[]`

Recommended error JSON:
```json
{
  "message": "Human-readable message"
}
```

## 3) APIs Required Next For Full App (Still Mock-Backed)

These modules are still using mock services in UI wiring and need remote implementations + wiring.

### Customer Catalog

1. `GET /catalog/categories`
- Response:
```json
{
  "categories": ["allItems", "vegetables", "fruits", "grains"]
}
```

2. `GET /catalog/products`
- Response:
```json
{
  "products": [
    {
      "id": "prod-1",
      "name": "Fresh Tomatoes",
      "subtitle": "Freshly harvested",
      "pricePerUnit": 280,
      "unitLabel": "kg",
      "imageUrl": "https://...",
      "category": "vegetables",
      "badge": "Organic"
    }
  ]
}
```

3. `POST /cart/items`
- Request:
```json
{
  "productId": "prod-1"
}
```

### Customer Cart

1. `GET /cart`
- Response:
```json
{
  "items": [
    {
      "id": "cart-1",
      "name": "Fresh Mangoes",
      "seller": "Kumar Farms",
      "location": "Kandy",
      "imageUrl": "https://...",
      "unitPrice": 250,
      "quantity": 2,
      "unitLabel": "kg"
    }
  ],
  "deliveryMethod": "homeDelivery"
}
```

2. `PATCH /cart/items/{itemId}`
- Request:
```json
{
  "quantity": 3
}
```
- Response should return updated `items` list.

3. `DELETE /cart/items/{itemId}`
- Response should return updated `items` list.

4. `DELETE /cart/items`
- Clear all cart items.
- Response should return `items: []`.

5. `PATCH /cart/delivery-method`
- Request:
```json
{
  "method": "homeDelivery"
}
```
- Response:
```json
{
  "deliveryMethod": "homeDelivery"
}
```

### Customer Payment

1. `POST /checkout/summary`
- Request:
```json
{
  "customerName": "string",
  "customerLocation": "string",
  "lines": [
    {
      "itemName": "string",
      "quantity": 2,
      "unitPrice": 250,
      "unitLabel": "kg"
    }
  ],
  "subtotal": 500,
  "deliveryFee": 250,
  "total": 750
}
```
- Response should return checkout shape (same fields), possibly recomputed by backend.

2. `POST /payments/submit`
- Request:
```json
{
  "checkoutData": { "...": "..." },
  "method": "mobileWallet|bankTransfer|cashOnDelivery",
  "mobileNumber": "optional"
}
```

### Customer Orders

1. `GET /customer/orders`
- Response:
```json
{
  "orders": [
    {
      "orderId": "#AGR82391",
      "dateLabel": "January 18, 2025",
      "totalAmount": 2500,
      "status": "shipping|delivered|pending|cancelled",
      "isRecent": true,
      "itemName": "optional",
      "quantityText": "optional",
      "location": "optional",
      "imageUrl": "optional",
      "itemsText": "optional"
    }
  ]
}
```

2. `POST /customer/orders/{orderId}/reorder`

### Customer Delivery

1. `GET /customer/delivery/tracking`
- Response:
```json
{
  "orderCode": "#2458",
  "statusLabel": "In Transit",
  "estimatedDeliveryLabel": "Today, 2:30 PM",
  "selectedOption": "selfPickup|deliveryService|thirdPartyLogistics",
  "timeline": [
    {
      "title": "Order Picked Up",
      "subtitle": "Today, 10:30 AM",
      "state": "done|active|pending"
    }
  ]
}
```

2. `PATCH /customer/delivery/option`
- Request:
```json
{
  "option": "deliveryService"
}
```
- Response should return full updated tracking payload.

### Customer Profile

1. `GET /customer/profile`
- Response:
```json
{
  "fullName": "string",
  "badgeText": "string",
  "phone": "string",
  "email": "string",
  "location": "string",
  "avatarUrl": "string",
  "recentOrders": [
    {
      "id": "#1234",
      "date": "March 15, 2025",
      "title": "Red Rice",
      "quantity": "Quantity: 5kg",
      "status": "shipping|delivered|pending|cancelled",
      "amount": 2500
    }
  ],
  "favoriteShops": [
    {
      "name": "Kunar's Farm",
      "category": "Vegetables"
    }
  ],
  "reviews": [
    {
      "shop": "Kunar's Farm",
      "review": "Great quality",
      "date": "March 15, 2025",
      "rating": 4.5
    }
  ]
}
```

### Farmer Orders + Messages

1. `GET /farmer/orders`
- Response:
```json
{
  "orders": [
    {
      "buyerName": "Kamal Perera",
      "orderCode": "#2025001",
      "quantityKg": 50,
      "totalPrice": 25000,
      "orderedOn": "Jan 15, 2025",
      "status": "pending|processing|shipped|rejected"
    }
  ]
}
```

2. `GET /farmer/conversations`
- Response:
```json
{
  "conversations": [
    {
      "name": "Kumara Perera",
      "preview": "message...",
      "time": "2:30 PM",
      "unreadCount": 2
    }
  ]
}
```

3. `PATCH /farmer/orders/{orderCode}/status`
- Request:
```json
{
  "status": "processing"
}
```
- Response should return updated order object.

### Farmer Wallet

1. `GET /farmer/wallet/summary`
- Response:
```json
{
  "totalEarnings": 12340,
  "pendingAmount": 46000
}
```

2. `GET /farmer/wallet/transactions`
- Response:
```json
{
  "transactions": [
    {
      "id": "txn-1",
      "type": "paymentReceived|withdrawal|invoicePaid",
      "title": "Payment Received",
      "subtitle": "From John Smith",
      "amount": 350,
      "timeLabel": "Today, 2:30 PM"
    }
  ]
}
```

3. `POST /farmer/wallet/withdrawals`
- Request optional:
```json
{
  "amount": 1200
}
```

### Farmer Profile

1. `GET /farmer/profile`
- Response:
```json
{
  "fullName": "string",
  "farmName": "string",
  "location": "string",
  "avatarUrl": "string",
  "description": "string",
  "badges": ["Organic Certified", "GMP"]
}
```

### Farmer Support

1. `GET /farmer/support`
- Response:
```json
{
  "heading": "How can we help you?",
  "subheading": "Choose from options",
  "options": [
    {
      "type": "faqsGuides|chatSupport|reportIssue",
      "title": "FAQs & Guides",
      "description": "...",
      "actionLabel": "View guides"
    }
  ],
  "quickActions": [
    {
      "type": "contactSupport|emailSupport",
      "label": "Contact Support"
    }
  ]
}
```

2. `POST /farmer/support/help-option`
- Request:
```json
{
  "type": "faqsGuides|chatSupport|reportIssue"
}
```
- Response:
```json
{
  "message": "string"
}
```

3. `POST /farmer/support/quick-action`
- Request:
```json
{
  "type": "contactSupport|emailSupport"
}
```
- Response:
```json
{
  "message": "string"
}
```

## 4) Manual Inputs Needed From You (Only Needed Items)

To complete remote wiring beyond auth + inventory, I need these inputs:

1. Your final endpoint paths if they differ from this document.
2. Auth header strategy for business APIs:
- Example: `Authorization: Bearer <token>`
- Which token source should be used in app (Firebase ID token, backend JWT, or both).
3. API response envelopes if they are fixed (for example always `{ "data": ... }`).
4. One staging base URL and one test user set (consumer + farmer).

Once you provide those, I can wire all remaining services and remove hardcoded mock service usage screen by screen.

## 5) Quick Run Commands

### Remote Auth + Remote Inventory

```bash
flutter run -d 00055348S000138 \
  --dart-define=AUTH_PROVIDER=remote \
  --dart-define=USE_MOCK_BACKEND=false \
  --dart-define=API_BASE_URL=https://<your-api-host>
```

### Firebase Auth + Remote Inventory

```bash
flutter run -d 00055348S000138 \
  --dart-define=AUTH_PROVIDER=firebase \
  --dart-define=USE_MOCK_BACKEND=false \
  --dart-define=API_BASE_URL=https://<your-api-host> \
  --dart-define=FIREBASE_EMAIL_LINK_URL=https://farmlink-auth.page.link/login \
  --dart-define=ANDROID_PACKAGE_NAME=com.example.mad_mini_project \
  --dart-define=IOS_BUNDLE_ID=com.example.madMiniProject \
  --dart-define=DEFAULT_PHONE_COUNTRY_CODE=+94
```
