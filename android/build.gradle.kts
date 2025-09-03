buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        // ✅ Use Android Gradle Plugin compatible with Kotlin DSL
        classpath("com.android.tools.build:gradle:8.3.2")
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:1.9.22")
        classpath("com.google.gms:google-services:4.4.2") // ✅ Needed for Firebase
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// ✅ Redirect build outputs to ../../build (keeps project root clean)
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

// ✅ Clean task
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
