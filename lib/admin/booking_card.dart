import 'package:flutter/material.dart';
import 'package:handyhelp/models/booking_model.dart';
import 'package:handyhelp/utils/constants.dart';

class BookingCard extends StatelessWidget {
	const BookingCard({
		super.key,
		required this.booking,
		required this.onTap,
	});

	final BookingModel booking;
	final VoidCallback onTap;

	Color _getStatusColor() {
		switch (booking.confirmationStatus) {
			case 'confirmed':
				return const Color(0xFF4CAF50);
			case 'declined':
				return const Color(0xFFF44336);
			case 'pending':
			default:
				return const Color(0xFFFFC107);
		}
	}

	String _getStatusLabel() {
		switch (booking.confirmationStatus) {
			case 'confirmed':
				return 'Confirmed Customer';
			case 'declined':
				return 'Customer Cancelled';
			case 'pending':
			default:
				return 'Pending';
		}
	}

	@override
	Widget build(BuildContext context) {
		return GestureDetector(
			onTap: onTap,
			child: Container(
				margin: const EdgeInsets.only(bottom: 12),
				padding: const EdgeInsets.all(16),
				decoration: BoxDecoration(
					color: Colors.white,
					borderRadius: BorderRadius.circular(16),
					border: Border.all(color: const Color(0xFFDCE7DF), width: 1),
					boxShadow: [
						BoxShadow(
							color: AppColors.primary.withOpacity(0.05),
							blurRadius: 8,
							offset: const Offset(0, 4),
						),
					],
				),
				child: Column(
					crossAxisAlignment: CrossAxisAlignment.start,
					children: [
						Row(
							mainAxisAlignment: MainAxisAlignment.spaceBetween,
							children: [
								Expanded(
									child: Column(
										crossAxisAlignment: CrossAxisAlignment.start,
										children: [
											Text(
												booking.serviceName,
												style: const TextStyle(
													fontSize: 16,
													fontWeight: FontWeight.w700,
													color: AppColors.textPrimary,
												),
												maxLines: 1,
												overflow: TextOverflow.ellipsis,
											),
											const SizedBox(height: 4),
											Text(
												'Customer ID: ${booking.customerId ?? 'N/A'}',
												style: const TextStyle(
													fontSize: 12,
													color: AppColors.textSecondary,
												),
											),
										],
									),
								),
								Container(
									padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
									decoration: BoxDecoration(
										color: _getStatusColor().withOpacity(0.15),
										borderRadius: BorderRadius.circular(8),
									),
									child: Text(
										_getStatusLabel(),
										style: TextStyle(
											fontSize: 11,
											fontWeight: FontWeight.w700,
											color: _getStatusColor(),
										),
									),
								),
							],
						),
						const SizedBox(height: 12),
						Row(
							children: [
								Icon(Icons.calendar_today_outlined, size: 14, color: AppColors.textSecondary),
								const SizedBox(width: 6),
								Text(
									'${booking.bookingDate.day}/${booking.bookingDate.month}/${booking.bookingDate.year}',
									style: const TextStyle(
										fontSize: 12,
										color: AppColors.textSecondary,
									),
								),
								const SizedBox(width: 16),
								Icon(Icons.access_time_outlined, size: 14, color: AppColors.textSecondary),
								const SizedBox(width: 6),
								Text(
									'${booking.bookingDate.hour.toString().padLeft(2, '0')}:${booking.bookingDate.minute.toString().padLeft(2, '0')}',
									style: const TextStyle(
										fontSize: 12,
										color: AppColors.textSecondary,
									),
								),
								const Spacer(),
								Text(
									booking.paymentMethod ?? 'N/A',
									style: const TextStyle(
										fontSize: 12,
										color: AppColors.textSecondary,
									),
								),
							],
						),
						if (booking.declineReason != null && booking.declineReason!.isNotEmpty) ...[
							const SizedBox(height: 12),
							Container(
								padding: const EdgeInsets.all(10),
								decoration: BoxDecoration(
									color: const Color(0xFFFDECEC),
									borderRadius: BorderRadius.circular(8),
									border: Border.all(color: const Color(0xFFF5BCBC)),
								),
								child: Text(
									'Note/Reason: ${booking.declineReason}',
									style: const TextStyle(
										fontSize: 12,
										color: Color(0xFFC24545),
									),
									maxLines: 2,
									overflow: TextOverflow.ellipsis,
								),
							),
						],
					],
				),
			),
		);
	}
}
