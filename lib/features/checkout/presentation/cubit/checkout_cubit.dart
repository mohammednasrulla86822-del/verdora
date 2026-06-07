import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum CheckoutStep { address, slot, payment, review }

enum PaymentMethod { upi, card, cod }

final class CheckoutState extends Equatable {
  const CheckoutState({
    this.step = CheckoutStep.address,
    this.address = '12 Race Course Road, Coimbatore — 641018',
    this.slotIndex = 0,
    this.payment = PaymentMethod.upi,
    this.processing = false,
  });

  final CheckoutStep step;
  final String address;
  final int slotIndex;
  final PaymentMethod payment;
  final bool processing;

  CheckoutState copyWith({
    CheckoutStep? step,
    String? address,
    int? slotIndex,
    PaymentMethod? payment,
    bool? processing,
  }) =>
      CheckoutState(
        step: step ?? this.step,
        address: address ?? this.address,
        slotIndex: slotIndex ?? this.slotIndex,
        payment: payment ?? this.payment,
        processing: processing ?? this.processing,
      );

  @override
  List<Object?> get props => [step, address, slotIndex, payment, processing];
}

class CheckoutCubit extends Cubit<CheckoutState> {
  CheckoutCubit() : super(const CheckoutState());

  void setStep(CheckoutStep step) => emit(state.copyWith(step: step));
  void setAddress(String a) => emit(state.copyWith(address: a));
  void setSlot(int i) => emit(state.copyWith(slotIndex: i));
  void setPayment(PaymentMethod m) => emit(state.copyWith(payment: m));

  Future<void> placeOrder() async {
    emit(state.copyWith(processing: true));
    await Future<void>.delayed(const Duration(milliseconds: 900));
    emit(state.copyWith(processing: false));
  }
}
