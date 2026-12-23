package com.example.blind_app

import java.io.File
import java.nio.ByteBuffer
import java.nio.ByteOrder
import org.tensorflow.lite.Interpreter

class LiteRows(
    val rows: IntArray,
    val labels: IntArray,
    val scores: FloatArray,
    val boxes: FloatArray,
)

// One open detector on the processor, no other chip is asked for
class LiteModel(path: String, threads: Int) {
    private val interpreter =
        Interpreter(File(path), Interpreter.Options().setNumThreads(threads))
    private val input = buffer(interpreter.getInputTensor(0).numBytes())
    private val outputs = Array(interpreter.outputTensorCount) {
        buffer(interpreter.getOutputTensor(it).numBytes())
    }
    private val boxesAt = outputs.indices.first { lastSize(it) == BOX_VALUES }
    private val scoresAt = outputs.indices.first { it != boxesAt }
    private val classes = lastSize(scoresAt)
    private val scores = FloatArray(outputs[scoresAt].capacity() / Float.SIZE_BYTES)
    private val boxes = FloatArray(outputs[boxesAt].capacity() / Float.SIZE_BYTES)

    fun run(pixels: ByteArray, minScore: Float): LiteRows {
        input.rewind()
        input.put(pixels)
        input.rewind()
        outputs.forEach { it.rewind() }
        interpreter.runForMultipleInputsOutputs(
            arrayOf(input),
            outputs.indices.associateWith { outputs[it] },
        )
        read(scoresAt, scores)
        read(boxesAt, boxes)
        return pick(minScore)
    }

    fun close() = interpreter.close()

    private fun pick(minScore: Float): LiteRows {
        val rows = ArrayList<Int>()
        val labels = ArrayList<Int>()
        for (row in 0 until scores.size / classes) {
            var best = 0
            for (label in 1 until classes) {
                if (scores[row * classes + label] > scores[row * classes + best]) best = label
            }
            if (scores[row * classes + best] < minScore) continue
            rows.add(row)
            labels.add(best)
        }
        return LiteRows(
            rows = rows.toIntArray(),
            labels = labels.toIntArray(),
            scores = FloatArray(rows.size) { scores[rows[it] * classes + labels[it]] },
            boxes = FloatArray(rows.size * BOX_VALUES) {
                boxes[rows[it / BOX_VALUES] * BOX_VALUES + it % BOX_VALUES]
            },
        )
    }

    private fun read(index: Int, target: FloatArray) {
        outputs[index].rewind()
        outputs[index].asFloatBuffer().get(target)
    }

    private fun lastSize(index: Int) = interpreter.getOutputTensor(index).shape().last()

    private fun buffer(bytes: Int) =
        ByteBuffer.allocateDirect(bytes).order(ByteOrder.nativeOrder())

    companion object {
        const val BOX_VALUES = 4
    }
}
