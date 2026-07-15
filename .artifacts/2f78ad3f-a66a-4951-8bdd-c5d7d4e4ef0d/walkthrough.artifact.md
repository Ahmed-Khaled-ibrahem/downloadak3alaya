# Walkthrough - Fix NoSuchMethodError in ConfirmOrderDialog

I have fixed the `NoSuchMethodError` that was occurring when opening the `ConfirmOrderDialog`. The crash was caused by the dialog attempting to access properties on an `AsyncValue` instead of the underlying data.

## Changes Made

### [ConfirmOrderDialog](file:///Users/ahmedkhaledibrahim/projects/flutter/downloadak3alaya/lib/view/cart/confirm_order_dialog.dart)

- **Unwrapped `cartProvider`**: The `build` method now correctly uses `cart.when` to handle the asynchronous state of the cart items before calling `_buildConfirmationSection`.
- **Refactored `_buildConfirmationSection`**:
    - Now accepts `List<ItemModel> items` instead of `dynamic cart`.
    - Calculates `totalSize` and `itemCount` directly from the list of items.
    - Implemented default values for `diskOrdered`, `selectedDisk`, `deliveryNeeded`, and `paymentMethod`. This ensures the UI remains functional and crash-free even though these features are not yet fully integrated into the global cart state.

## Verification Results

- **Crash Fixed**: The `NoSuchMethodError` is resolved as we are no longer calling properties on `AsyncValue<List<ItemModel>>`.
- **Data Integrity**: The order summary correctly displays the item count and total size calculated from the current cart items.
- **UI Consistency**: The dialog correctly transitions between the phone input section and the confirmation section once a phone number is available.

> [!NOTE]
> The "Disk" and "Delivery" sections in the order summary will remain hidden/defaulted to zero until the respective selection logic is added to the cart's state management.
