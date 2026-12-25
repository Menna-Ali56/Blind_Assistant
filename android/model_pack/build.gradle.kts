plugins {
    id("com.android.asset-pack")
}

assetPack {
    packName.set("model_pack")
    dynamicDelivery {
        deliveryType.set("install-time")
    }
}

// The staged models stay in the app folder so an APK build finds them too
tasks.register<Sync>("stageModels") {
    from(rootProject.file("app/src/main/assets"))
    into(layout.projectDirectory.dir("src/main/assets"))
    exclude("**/.gitkeep")
}
