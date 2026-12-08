package com.birdnet.birdnet_live

import android.app.backup.BackupAgent
import android.app.backup.BackupDataInput
import android.app.backup.BackupDataOutput
import android.app.backup.FullBackupDataOutput
import android.content.Context
import android.os.ParcelFileDescriptor

/**
 * Keeps the app's data out of Android's backup and device-to-device transfer
 * once the user switched off Settings > Export & Sync > Device backup
 * (PrefKeys.androidBackup). While it is on, the default, Android backs up
 * what res/xml/backup_rules.xml and res/xml/data_extraction_rules.xml list.
 */
class AppBackupAgent : BackupAgent() {
    override fun onFullBackup(data: FullBackupDataOutput) {
        // shared_preferences stores Dart keys with a "flutter." prefix.
        val enabled = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            .getBoolean("flutter.android_backup_enabled", true)
        if (enabled) super.onFullBackup(data)
    }

    // Key-value backup is not used (android:fullBackupOnly="true").
    override fun onBackup(
        oldState: ParcelFileDescriptor?,
        data: BackupDataOutput?,
        newState: ParcelFileDescriptor?,
    ) = Unit

    override fun onRestore(
        data: BackupDataInput?,
        appVersionCode: Int,
        newState: ParcelFileDescriptor?,
    ) = Unit
}
