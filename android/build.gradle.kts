buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        // Thay 8.x.x bằng phiên bản thực tế, ví dụ 8.2.1
        classpath("com.android.tools.build:gradle:8.2.1") 
        // Plugin cho Google Services (Firebase)
        classpath("com.google.gms:google-services:4.3.15")
        // Plugin cho Kotlin
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:1.9.0")
    }
}
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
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