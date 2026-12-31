// Keep checkout and cache paths out of JNI's debug metadata and ELF build ID.
project(":jni") {
    pluginManager.withPlugin("com.android.library") {
        val sdkRoot = extensions.getByType<com.android.build.api.variant.LibraryAndroidComponentsExtension>()
            .sdkComponents.sdkDirectory.get().asFile
        val jniRoot = projectDir.parentFile
        extensions.configure<com.android.build.api.dsl.LibraryExtension> {
            defaultConfig.externalNativeBuild.cmake {
                cFlags.add("-fdebug-compilation-dir=.")
                cFlags.add("-fdebug-prefix-map=$jniRoot=/jni")
                cFlags.add("-fdebug-prefix-map=$sdkRoot=/android-sdk")
            }
        }
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
