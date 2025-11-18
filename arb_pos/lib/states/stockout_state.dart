abstract class StockoutState {}
class StockoutInitial extends StockoutState {}
class StockoutLoading extends StockoutState {}
class StockoutLoaded extends StockoutState {
  final List stockoutItems;
  StockoutLoaded(this.stockoutItems);
}
class StockoutError extends StockoutState {
  final String error;
  StockoutError(this.error);
}
