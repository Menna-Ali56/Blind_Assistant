package com.example.blind_app

import java.security.KeyFactory
import java.security.Signature
import java.security.spec.X509EncodedKeySpec

// Checks who wrote the list of models
object ModelSignature {
    // A broken key or signature is the same as a wrong one
    fun isValid(publicKey: ByteArray, data: ByteArray, signature: ByteArray): Boolean = try {
        val key = KeyFactory.getInstance("EC")
            .generatePublic(X509EncodedKeySpec(publicKey))
        Signature.getInstance("SHA256withECDSA").run {
            initVerify(key)
            update(data)
            verify(signature)
        }
    } catch (_: Exception) {
        false
    }
}
