import '../data/repositories/scheduler_repository.dart';
import '../models/scheduler_task.dart';
import '../models/walk_in_enums.dart';

class SchedulerManager {
  SchedulerManager(this._schedulerRepository);

  final SchedulerRepository _schedulerRepository;

  Future<int> publishTask(PublishTaskCommand command) async {
    final now = DateTime.now();
    final task = SchedulerTask(
      title: command.title,
      type: command.type,
      category: command.category,
      priority: command.priority,
      status: TaskStatus.pending,
      scheduledAt: command.scheduledAt,
      deadlineAt: command.deadlineAt,
      notes: command.notes,
      linkedCustomerId: command.linkedCustomerId,
      linkedOrderId: command.linkedOrderId,
      assignedStaffId: command.assignedStaffId,
      producer: command.producer,
      sourceRef: command.sourceRef,
      requiresConfirmation: command.requiresConfirmation,
      createdAt: now,
      updatedAt: now,
    );

    final taskId = await _schedulerRepository.publishTask(task);

    if (command.scheduledAt.isAfter(now)) {
      await _schedulerRepository.enqueueLocalNotificationJob(
        taskId: taskId,
        action: 'schedule',
        runAt: command.scheduledAt,
      );
    }

    return taskId;
  }

  Future<void> publishWalkInOrderTask({
    required int orderId,
    required FulfilmentType fulfilmentType,
    required DateTime? scheduledAt,
    String? deliverySlotLabel,
  }) async {
    if (scheduledAt == null || fulfilmentType == FulfilmentType.takeAway) {
      return;
    }

    final taskType = fulfilmentType == FulfilmentType.pickupLater
        ? TaskType.pickup
        : TaskType.delivery;
    final title = fulfilmentType == FulfilmentType.pickupLater
        ? 'Pickup order #$orderId'
        : 'Delivery order #$orderId';

    final slotNote = _deliverySlotLabel((deliverySlotLabel ?? '').trim());

    await publishTask(
      PublishTaskCommand(
        title: title,
        type: taskType,
        category: TaskCategory.delivery,
        priority: TaskPriority.high,
        scheduledAt: scheduledAt,
        linkedOrderId: orderId,
        producer: TaskProducer.walkIn,
        sourceRef: 'walkin_order_${orderId}_${taskType.name}',
        requiresConfirmation: true,
        notes: slotNote.isEmpty
            ? 'Published from walk-in confirmation'
            : 'Published from walk-in confirmation ($slotNote)',
      ),
    );
  }

  Future<List<SchedulerTask>> getOperationalQueue({
    required DateTime selectedDate,
    String? searchQuery,
  }) {
    return _schedulerRepository.getOperationalQueue(
      selectedDate: selectedDate,
      searchQuery: searchQuery,
    );
  }

  Future<List<SchedulerTask>> getHistory({
    int limit = 100,
    int offset = 0,
  }) {
    return _schedulerRepository.getHistory(limit: limit, offset: offset);
  }

  Future<List<SchedulerTask>> getCompleted({
    DateTime? start,
    DateTime? end,
  }) {
    return _schedulerRepository.getCompleted(start: start, end: end);
  }

  Future<SchedulerTodaySummary> getTodaySummary() {
    return _schedulerRepository.getTodaySummary();
  }

  Future<void> markInProgress(int taskId) {
    return _schedulerRepository.updateTaskStatus(taskId, TaskStatus.inProgress);
  }

  Future<void> markCompleted(int taskId) {
    return _schedulerRepository.updateTaskStatus(taskId, TaskStatus.completed);
  }

  Future<void> markDeferred(int taskId) {
    return _schedulerRepository.updateTaskStatus(taskId, TaskStatus.deferred);
  }

  Future<int> createManualTask({
    required String title,
    required DateTime scheduledAt,
    required TaskPriority priority,
    String? notes,
  }) {
    return publishTask(
      PublishTaskCommand(
        title: title,
        type: TaskType.personalTask,
        category: TaskCategory.operational,
        priority: priority,
        scheduledAt: scheduledAt,
        notes: notes,
        producer: TaskProducer.manual,
      ),
    );
  }

  Future<void> editTask({
    required int taskId,
    required String title,
    required TaskPriority priority,
    required DateTime scheduledAt,
    String? notes,
  }) {
    return _schedulerRepository.updateTask(
      taskId: taskId,
      title: title,
      priority: priority,
      scheduledAt: scheduledAt,
      notes: notes,
    );
  }

  Future<void> deleteTask(int taskId) {
    return _schedulerRepository.softDeleteTask(taskId);
  }

  String _deliverySlotLabel(String raw) {
    if (raw.isEmpty) return '';
    if (raw.startsWith('custom_')) {
      final time = raw.replaceFirst('custom_', '');
      return 'Custom Time ($time)';
    }

    switch (raw) {
      case 'morning':
        return 'Morning (8-10)';
      case 'late_morning':
        return 'Late Morning (10-1)';
      case 'afternoon':
        return 'Afternoon (1-4)';
      case 'evening':
        return 'Evening (4-7)';
      case 'night':
        return 'Night (7-10)';
      case 'midnight':
        return 'Midnight (11-12:30)';
      case 'custom':
        return 'Custom Time';
      default:
        return raw;
    }
  }
}
