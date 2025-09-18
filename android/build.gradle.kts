import org.gradle.api.tasks.Delete
import org.gradle.api.file.Directory

// ✅ Top-level build.gradle.kts
buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        // Android Gradle Plugin
        classpath("com.android.tools.build:gradle:8.1.1")
        // Google Services Plugin (needed for Firebase)
        classpath("com.google.gms:google-services:4.4.2")
    }
}

// All projects repositories
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Change root build directory
val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.set(newBuildDir)

// Change subproject build directories
subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.set(newSubprojectBuildDir)
}

// Make subprojects depend on :app evaluation
subprojects {
    project.evaluationDependsOn(":app")
}

// Clean task
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}