import 'package:watch_it/watch_it.dart';

import '../../domain/use_cases/watch_shown_code_use_case.dart';
import '../../domain/use_cases/start_sending_codes_use_case.dart';
import '../../domain/use_cases/stop_sending_codes_use_case.dart';
import '../../domain/use_cases/watch_received_codes_use_case.dart';
import '../../domain/use_cases/start_receiving_codes_use_case.dart';
import '../../domain/use_cases/receive_code_use_case.dart';
import '../../domain/use_cases/apply_received_codes_use_case.dart';
import '../../domain/use_cases/stop_receiving_codes_use_case.dart';
import '../../domain/use_cases/is_sync_supported_use_case.dart';
import '../../domain/use_cases/apply_sync_changes_use_case.dart';
import '../../domain/use_cases/start_sync_hosting_use_case.dart';
import '../../domain/use_cases/stop_sync_use_case.dart';
import '../../domain/use_cases/sync_with_device_use_case.dart';
import '../../domain/use_cases/watch_sync_state_use_case.dart';

/// The use case that watches the synchronisation; call it to get the [ValueListenable].
WatchSyncStateUseCase get watchSyncStateUseCase => di<WatchSyncStateUseCase>();

/// The use case that tells whether this platform can synchronise.
IsSyncSupportedUseCase get isSyncSupportedUseCase => di<IsSyncSupportedUseCase>();

/// The use case that makes this device wait for another one.
StartSyncHostingUseCase get startSyncHostingUseCase => di<StartSyncHostingUseCase>();

/// The use case that synchronises with the device showing a code.
SyncWithDeviceUseCase get syncWithDeviceUseCase => di<SyncWithDeviceUseCase>();

/// The use case that stops the synchronisation.
StopSyncUseCase get stopSyncUseCase => di<StopSyncUseCase>();

/// The use case that goes on with a synchronisation after the changes are chosen.
ApplySyncChangesUseCase get applySyncChangesUseCase => di<ApplySyncChangesUseCase>();

/// The use case that gives the QR code to show now.
WatchShownCodeUseCase get watchShownCodeUseCase => di<WatchShownCodeUseCase>();

/// The use case that starts showing the library as QR codes.
StartSendingCodesUseCase get startSendingCodesUseCase => di<StartSendingCodesUseCase>();

/// The use case that stops showing QR codes.
StopSendingCodesUseCase get stopSendingCodesUseCase => di<StopSendingCodesUseCase>();

/// The use case that gives the state of the transfer read from QR codes.
WatchReceivedCodesUseCase get watchReceivedCodesUseCase => di<WatchReceivedCodesUseCase>();

/// The use case that gets ready to read a new transfer.
StartReceivingCodesUseCase get startReceivingCodesUseCase => di<StartReceivingCodesUseCase>();

/// The use case that takes the content of a QR code the camera saw.
ReceiveCodeUseCase get receiveCodeUseCase => di<ReceiveCodeUseCase>();

/// The use case that makes the received changes that are ticked.
ApplyReceivedCodesUseCase get applyReceivedCodesUseCase => di<ApplyReceivedCodesUseCase>();

/// The use case that forgets what was received.
StopReceivingCodesUseCase get stopReceivingCodesUseCase => di<StopReceivingCodesUseCase>();
