package com.lifecharger.googlesignin

import android.app.Activity
import android.os.CancellationSignal
import android.util.Log
import androidx.credentials.ClearCredentialStateRequest
import androidx.credentials.CredentialManager
import androidx.credentials.CredentialManagerCallback
import androidx.credentials.CustomCredential
import androidx.credentials.GetCredentialRequest
import androidx.credentials.GetCredentialResponse
import androidx.credentials.exceptions.ClearCredentialException
import androidx.credentials.exceptions.GetCredentialCancellationException
import androidx.credentials.exceptions.GetCredentialException
import androidx.credentials.exceptions.NoCredentialException
import com.google.android.libraries.identity.googleid.GetGoogleIdOption
import com.google.android.libraries.identity.googleid.GetSignInWithGoogleOption
import com.google.android.libraries.identity.googleid.GoogleIdTokenCredential
import org.godotengine.godot.Godot
import org.godotengine.godot.plugin.GodotPlugin
import org.godotengine.godot.plugin.SignalInfo
import org.godotengine.godot.plugin.UsedByGodot
import java.util.concurrent.Executors

/**
 * Godot Android plugin (v2): Google sign-in through Android Credential Manager, returning a Google ID token
 * whose audience is the game's OAuth WEB client (serverClientId). The game sends that token to the
 * lifecharger-accounts worker as `Authorization: Bearer <token>`.
 *
 * GDScript singleton: LcGoogleSignIn
 *
 * Methods
 *   signIn(serverClientId, nonce)        interactive "Sign in with Google" sheet (account chooser)
 *   signInSilently(serverClientId, nonce) a fresh token for an account that already signed in to this app, no UI
 *                                         (auto-select; fails with "no_credential" when there is none)
 *   signOut()                            clears the Credential Manager state (next silent sign-in needs the sheet)
 *
 * Signals
 *   sign_in_succeeded(id_token: String, email: String, display_name: String, silent: bool)
 *   sign_in_failed(code: String, message: String, silent: bool)
 *       code: "canceled" | "no_credential" | "no_activity" | "bad_credential" | "error"
 *   signed_out(ok: bool)
 */
class LcGoogleSignInPlugin(godot: Godot) : GodotPlugin(godot) {

    companion object {
        private const val TAG = "LcGoogleSignIn"
        private const val SIGNAL_OK = "sign_in_succeeded"
        private const val SIGNAL_FAILED = "sign_in_failed"
        private const val SIGNAL_SIGNED_OUT = "signed_out"
    }

    private val executor = Executors.newSingleThreadExecutor()

    override fun getPluginName(): String = "LcGoogleSignIn"

    override fun getPluginSignals(): Set<SignalInfo> = setOf(
        SignalInfo(SIGNAL_OK, String::class.java, String::class.java, String::class.java, java.lang.Boolean::class.java),
        SignalInfo(SIGNAL_FAILED, String::class.java, String::class.java, java.lang.Boolean::class.java),
        SignalInfo(SIGNAL_SIGNED_OUT, java.lang.Boolean::class.java),
    )

    @UsedByGodot
    fun signIn(serverClientId: String, nonce: String) {
        val b = GetSignInWithGoogleOption.Builder(serverClientId)
        if (nonce.isNotEmpty()) b.setNonce(nonce)
        request(GetCredentialRequest.Builder().addCredentialOption(b.build()).build(), false)
    }

    @UsedByGodot
    fun signInSilently(serverClientId: String, nonce: String) {
        val b = GetGoogleIdOption.Builder()
            .setServerClientId(serverClientId)
            .setFilterByAuthorizedAccounts(true)
            .setAutoSelectEnabled(true)
        if (nonce.isNotEmpty()) b.setNonce(nonce)
        request(GetCredentialRequest.Builder().addCredentialOption(b.build()).build(), true)
    }

    @UsedByGodot
    fun signOut() {
        val act: Activity = activity ?: run {
            emitSignal(SIGNAL_SIGNED_OUT, false)
            return
        }
        CredentialManager.create(act).clearCredentialStateAsync(
            ClearCredentialStateRequest(), CancellationSignal(), executor,
            object : CredentialManagerCallback<Void?, ClearCredentialException> {
                override fun onResult(result: Void?) {
                    emitSignal(SIGNAL_SIGNED_OUT, true)
                }

                override fun onError(e: ClearCredentialException) {
                    Log.w(TAG, "clearCredentialState failed: ${e.type}")
                    emitSignal(SIGNAL_SIGNED_OUT, false)
                }
            })
    }

    private fun request(req: GetCredentialRequest, silent: Boolean) {
        val act: Activity = activity ?: run {
            emitSignal(SIGNAL_FAILED, "no_activity", "no activity", silent)
            return
        }
        act.runOnUiThread {
            CredentialManager.create(act).getCredentialAsync(
                act, req, CancellationSignal(), executor,
                object : CredentialManagerCallback<GetCredentialResponse, GetCredentialException> {
                    override fun onResult(result: GetCredentialResponse) = handle(result, silent)

                    override fun onError(e: GetCredentialException) {
                        val code = when (e) {
                            is GetCredentialCancellationException -> "canceled"
                            is NoCredentialException -> "no_credential"
                            else -> "error"
                        }
                        Log.w(TAG, "getCredential failed ($code): ${e.type}")
                        emitSignal(SIGNAL_FAILED, code, e.type, silent)
                    }
                })
        }
    }

    private fun handle(result: GetCredentialResponse, silent: Boolean) {
        val c = result.credential
        if (c is CustomCredential && c.type == GoogleIdTokenCredential.TYPE_GOOGLE_ID_TOKEN_CREDENTIAL) {
            try {
                val g = GoogleIdTokenCredential.createFrom(c.data)
                emitSignal(SIGNAL_OK, g.idToken, g.id, g.displayName ?: "", silent)
            } catch (e: Exception) {
                Log.w(TAG, "bad Google ID token credential", e)
                emitSignal(SIGNAL_FAILED, "bad_credential", e.javaClass.simpleName, silent)
            }
        } else {
            emitSignal(SIGNAL_FAILED, "bad_credential", c.type, silent)
        }
    }
}
