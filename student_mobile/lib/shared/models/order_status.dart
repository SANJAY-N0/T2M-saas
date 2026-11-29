/// Mirrors the backend `orders.status` CHECK constraint exactly.
enum OrderStatus { placed, accepted, preparing, ready, completed, cancelled, refunded }

OrderStatus parseOrderStatus(String value) {
  return switch (value.toUpperCase()) {
    'PLACED' => OrderStatus.placed,
    'ACCEPTED' => OrderStatus.accepted,
    'PREPARING' => OrderStatus.preparing,
    'READY' => OrderStatus.ready,
    'COMPLETED' => OrderStatus.completed,
    'CANCELLED' => OrderStatus.cancelled,
    'REFUNDED' => OrderStatus.refunded,
    _ => OrderStatus.placed,
  };
}

extension OrderStatusX on OrderStatus {
  String get serverValue => switch (this) {
        OrderStatus.placed => 'PLACED',
        OrderStatus.accepted => 'ACCEPTED',
        OrderStatus.preparing => 'PREPARING',
        OrderStatus.ready => 'READY',
        OrderStatus.completed => 'COMPLETED',
        OrderStatus.cancelled => 'CANCELLED',
        OrderStatus.refunded => 'REFUNDED',
      };

  String get label => switch (this) {
        OrderStatus.placed => 'Order Placed',
        OrderStatus.accepted => 'Accepted',
        OrderStatus.preparing => 'Preparing',
        OrderStatus.ready => 'Ready for Pickup',
        OrderStatus.completed => 'Completed',
        OrderStatus.cancelled => 'Cancelled',
        OrderStatus.refunded => 'Refunded',
      };

  bool get isTerminal => switch (this) {
        OrderStatus.completed || OrderStatus.cancelled || OrderStatus.refunded => true,
        _ => false,
      };

  bool get isException => switch (this) {
        OrderStatus.cancelled || OrderStatus.refunded => true,
        _ => false,
      };

  /// Ordered stages shown in the progress timeline.
  static const List<OrderStatus> progressStages = <OrderStatus>[
    OrderStatus.placed,
    OrderStatus.accepted,
    OrderStatus.preparing,
    OrderStatus.ready,
    OrderStatus.completed,
  ];
}
