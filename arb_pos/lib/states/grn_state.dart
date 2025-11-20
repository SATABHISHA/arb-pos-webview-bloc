abstract class GrnState {}
class GrnInitial extends GrnState {}
class GrnLoading extends GrnState {}
class GrnLoaded extends GrnState {
  final List grnItems;
  GrnLoaded(this.grnItems);
}
class GrnError extends GrnState {
  final String error;
  GrnError(this.error);
}
