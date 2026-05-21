part of 'actor_detail_cubit.dart';

enum ActorDetailStatus { initial, loading, loaded, error }

class ActorDetailState extends Equatable {
  const ActorDetailState({
    this.status = ActorDetailStatus.initial,
    this.person,
    this.isBookmarked = false,
    this.error,
  });

  final ActorDetailStatus status;
  final Person? person;
  final bool isBookmarked;
  final String? error;

  ActorDetailState copyWith({
    ActorDetailStatus? status,
    Person? person,
    bool? isBookmarked,
    String? error,
  }) {
    return ActorDetailState(
      status: status ?? this.status,
      person: person ?? this.person,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, person, isBookmarked, error];
}
