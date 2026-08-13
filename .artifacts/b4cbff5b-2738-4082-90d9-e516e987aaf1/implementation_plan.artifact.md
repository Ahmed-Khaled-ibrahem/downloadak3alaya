# Refactor Orders and Order Details to match Cart Details

This plan aims to refactor the "Orders History" and "Order Items" (Order Details) screens to match the well-structured and clean design of the "Cart Details" screen, including features like pagination and category filtering.

## User Review Required

> [!IMPORTANT]
> The pagination for the Orders History list will be implemented as an "Infinite Scroll" or "Paginated List" depending on the number of orders.
> Filtering for categories will be implemented for the *items within an order* (Order Details screen), as per the user's request.

## Proposed Changes

### [Component Name] Providers

#### [NEW] [order_details_provider.dart](file:///Users/ahmedkhaledibrahim/projects/flutter/downloadak3alaya/lib/providers/orders/order_details_provider.dart)
- `orderDetailsPageProvider(orderId)`: StateProvider for current page.
- `orderDetailsCategoryFilterProvider(orderId)`: StateProvider for category filter.
- `orderCategorySummaryProvider(orderId)`: FutureProvider to get category counts for a specific order.
- `paginatedOrderItemsProvider(orderId)`: FutureProvider to fetch items for a specific order with pagination and category filtering.

#### [MODIFY] [orders_provider.dart](file:///Users/ahmedkhaledibrahim/projects/flutter/downloadak3alaya/lib/providers/orders/orders_provider.dart)
- Add a paginated version of `ordersProvider` if necessary, or update it to handle large lists more efficiently.

### [Component Name] Views

#### [MODIFY] [orders_history_screen.dart](file:///Users/ahmedkhaledibrahim/projects/flutter/downloadak3alaya/lib/view/orders/orders_history_screen.dart)
- Refactor the UI to be cleaner and more consistent with `CartDetailsScreen`.
- Implement pagination for the list of orders.

#### [MODIFY] [order_items_screen.dart](file:///Users/ahmedkhaledibrahim/projects/flutter/downloadak3alaya/lib/view/orders/order_items_screen.dart)
- Refactor UI to match `CartDetailsScreen` (using `CustomScrollView`, `SliverGrid`).
- Add category chips for filtering.
- Use the new paginated providers for items.

## Verification Plan

### Automated Tests
- I'll verify the code builds and that the providers correctly fetch and filter data using unit tests if applicable, but mostly through manual verification since I don't have a full test suite setup for Supabase.

### Manual Verification
- Check "Orders History" screen: Ensure it loads orders, shows them in a clean list, and paginates correctly.
- Check "Order Items" screen: Ensure items are displayed in a grid, category chips appear and work correctly, and pagination works.
- Verify both screens match the look and feel of "Cart Details".
