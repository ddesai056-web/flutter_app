import 'package:flutter/material.dart';

class ApplicationStatusStepper extends StatelessWidget {
  final String currentStatus;

  const ApplicationStatusStepper({
    super.key,
    required this.currentStatus,
  });

  int get _currentStepIndex {
    switch (currentStatus.toLowerCase()) {
      case 'new':
        return 0;
      case 'shortlisted':
        return 1;
      case 'interview':
      case 'interviewing':
        return 2;
      case 'selected':
      case 'hired':
        return 3;
      case 'rejected':
        return -1; // Special rejected state
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRejected = currentStatus.toLowerCase() == 'rejected';
    final stepIndex = _currentStepIndex;

    final steps = [
      'Application Submitted',
      'Shortlisted',
      'Interview Scheduled',
      'Selected',
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Application Progress',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isRejected
                      ? Colors.red.withOpacity(0.1)
                      : (stepIndex == 3
                          ? Colors.green.withOpacity(0.1)
                          : const Color(0xFF6C63FF).withOpacity(0.1)),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  currentStatus.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isRejected
                        ? Colors.red
                        : (stepIndex == 3 ? Colors.green : const Color(0xFF6C63FF)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Stepper Items
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: steps.length,
            separatorBuilder: (context, index) {
              final isLineCompleted = !isRejected && stepIndex > index;
              return Container(
                margin: const EdgeInsets.only(left: 15),
                height: 24,
                width: 2,
                color: isLineCompleted ? const Color(0xFF6C63FF) : Colors.grey.shade300,
              );
            },
            itemBuilder: (context, index) {
              final isCompleted = !isRejected && stepIndex >= index;
              final isCurrent = !isRejected && stepIndex == index;

              return Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isCompleted
                          ? const Color(0xFF6C63FF)
                          : Colors.grey.shade100,
                      border: Border.all(
                        color: isCompleted
                            ? const Color(0xFF6C63FF)
                            : (isCurrent
                                ? const Color(0xFF6C63FF)
                                : Colors.grey.shade400),
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: isCompleted
                          ? const Icon(Icons.check, size: 18, color: Colors.white)
                          : Text(
                              '${index + 1}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: isCurrent
                                    ? const Color(0xFF6C63FF)
                                    : Colors.grey.shade600,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          steps[index],
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isCompleted || isCurrent
                                ? FontWeight.bold
                                : FontWeight.w500,
                            color: isCompleted || isCurrent
                                ? Colors.black87
                                : Colors.grey.shade500,
                          ),
                        ),
                        if (isCurrent)
                          const Text(
                            'Current Stage',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF6C63FF),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),

          if (isRejected) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: const Row(
                children: [
                  Icon(Icons.cancel_outlined, color: Colors.red, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'This application has been rejected by the recruiter.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.red,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class ApplicationStatusHistoryTimeline extends StatelessWidget {
  final List<dynamic> history;
  final List<dynamic>? interviews;

  const ApplicationStatusHistoryTimeline({
    super.key,
    required this.history,
    this.interviews,
  });

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return 'Date not specified';
    try {
      final dt = DateTime.parse(raw).toLocal();
      final year = dt.year;
      final month = dt.month.toString().padLeft(2, '0');
      final day = dt.day.toString().padLeft(2, '0');
      final hour = dt.hour.toString().padLeft(2, '0');
      final minute = dt.minute.toString().padLeft(2, '0');
      return '$day-$month-$year $hour:$minute';
    } catch (_) {
      return raw.replaceFirst('T', ' ').split('.').first;
    }
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'new':
        return Colors.blue;
      case 'shortlisted':
        return Colors.orange;
      case 'interview':
        return const Color(0xFF6C63FF);
      case 'selected':
      case 'hired':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.history_toggle_off, size: 36, color: Colors.grey.shade400),
              const SizedBox(height: 8),
              Text(
                'No status history recorded yet.',
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      );
    }

    // Sort chronologically
    final sorted = List<Map<String, dynamic>>.from(
      history.whereType<Map<String, dynamic>>(),
    );
    sorted.sort((a, b) {
      final aDate = a['changed_at']?.toString() ?? '';
      final bDate = b['changed_at']?.toString() ?? '';
      return aDate.compareTo(bDate);
    });

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.history, size: 18, color: Color(0xFF6C63FF)),
              const SizedBox(width: 8),
              const Text(
                'Status History Timeline',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const Spacer(),
              Text(
                '${sorted.length} records',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: sorted.length,
            itemBuilder: (context, index) {
              final item = sorted[index];
              final oldStatus = item['old_status']?.toString();
              final newStatus = item['new_status']?.toString() ?? 'Updated';
              final remarks = item['remarks']?.toString();
              final dateStr = _formatDate(item['changed_at']?.toString());
              final color = _getStatusColor(newStatus);
              final isLast = index == sorted.length - 1;

              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Timeline indicator column
                    Column(
                      children: [
                        Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: color,
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: color.withOpacity(0.4),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                        if (!isLast)
                          Expanded(
                            child: Container(
                              width: 2,
                              color: Colors.grey.shade200,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    // Timeline Content
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    if (oldStatus != null && oldStatus.isNotEmpty) ...[
                                      Text(
                                        oldStatus.toUpperCase(),
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                      const Padding(
                                        padding: EdgeInsets.symmetric(horizontal: 4.0),
                                        child: Icon(Icons.arrow_forward, size: 12, color: Colors.grey),
                                      ),
                                    ],
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: color.withOpacity(0.12),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        newStatus.toUpperCase(),
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: color,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  dateStr,
                                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                                ),
                              ],
                            ),
                            if (remarks != null && remarks.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: Colors.grey.shade200),
                                ),
                                child: Text(
                                  remarks,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.black87,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          if (interviews != null && interviews!.isNotEmpty) ...[
            const Divider(),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.video_call_outlined, size: 18, color: Color(0xFF6C63FF)),
                const SizedBox(width: 8),
                const Text(
                  'Interview Details',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...interviews!.map((itv) {
              final itvMap = itv is Map ? itv : {};
              final date = itvMap['interview_date'] ?? '';
              final time = itvMap['interview_time'] ?? '';
              final platform = itvMap['interview_platform'] ?? 'Video Call';
              final linkOrLoc = itvMap['meeting_link_or_location'] ?? '';
              final itvStatus = itvMap['interview_status'] ?? 'Scheduled';

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF6C63FF).withOpacity(0.06),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF6C63FF).withOpacity(0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$platform ($itvStatus)',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF6C63FF),
                          ),
                        ),
                        Text(
                          '$date $time',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    if (linkOrLoc.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Link / Location: $linkOrLoc',
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                      ),
                    ],
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
