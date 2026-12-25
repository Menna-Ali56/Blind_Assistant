package com.example.blind_app

import java.security.KeyPairGenerator
import java.security.Signature
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class ModelSignatureTest {
    private val pair = KeyPairGenerator.getInstance("EC").apply { initialize(256) }.generateKeyPair()
    private val key = pair.public.encoded
    private val data = "currency\n2\nhttps://models.example/a.onnx\nhash\n10".toByteArray()

    private fun sign(text: ByteArray): ByteArray = Signature.getInstance("SHA256withECDSA").run {
        initSign(pair.private)
        update(text)
        sign()
    }

    @Test
    fun theRightKeyIsAccepted() = assertTrue(ModelSignature.isValid(key, data, sign(data)))

    @Test
    fun changedTextIsRefused() =
        assertFalse(ModelSignature.isValid(key, data + 1, sign(data)))

    @Test
    fun brokenValuesAreRefused() {
        assertFalse(ModelSignature.isValid(byteArrayOf(1), data, sign(data)))
        assertFalse(ModelSignature.isValid(key, data, byteArrayOf(1)))
    }
}
