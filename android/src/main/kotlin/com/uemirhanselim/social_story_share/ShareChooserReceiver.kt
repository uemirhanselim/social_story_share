package com.uemirhanselim.social_story_share

import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import androidx.core.content.IntentCompat

/**
 * Receives the app the user picked in the share sheet. Android sends it through
 * the IntentSender passed to Intent.createChooser.
 */
class ShareChooserReceiver : BroadcastReceiver() {
    override fun onReceive(
        context: Context,
        intent: Intent,
    ) {
        val component =
            IntentCompat.getParcelableExtra(intent, Intent.EXTRA_CHOSEN_COMPONENT, ComponentName::class.java)
        chosenPackage = component?.packageName
    }

    companion object {
        @Volatile
        var chosenPackage: String? = null
    }
}
