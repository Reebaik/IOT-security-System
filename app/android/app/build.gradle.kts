// Define versions in a central place (optional but good practice)
// val agpVersion = "8.2.0"
// val kotlinVersion = "1.9.20" // Use a version compatible with your AGP
// val googleServicesVersion = "4.4.2" // Check Firebase docs for latest compatible version

buildscript {
    // Define repositories for build script dependencies (plugins)
    repositories {
        google()        // Repository for Android and Google plugins/libraries
        mavenCentral()  // General repository for many Java/Kotlin libraries
    }
    // Define build script dependencies (plugins themselves)
    dependencies {
        // Android Gradle Plugin (AGP) - handles Android builds
        classpath("com.android.tools.build:gradle:8.2.0") // Or use variable: classpath("com.android.tools.build:gradle:$agpVersion")

        // Kotlin Gradle Plugin (Required if using Kotlin in build scripts or Android code)
        // classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlinVersion")

        // Google Services Gradle Plugin (Required for Firebase)
        classpath("com.google.gms:google-services:4.4.2") // Or use variable: classpath("com.google.gms:google-services:$googleServicesVersion")

        // Add other buildscript dependencies if needed (e.g., Crashlytics plugin)
    }
}

// Apply plugins globally if necessary (less common in project-level kts)
// plugins { ... }

// Configuration for all sub-projects (including the :app module)
allprojects {
    // Define repositories where project dependencies (libraries used by your app) are located
    repositories {
        google()        // Repository for AndroidX, Firebase, Google Play Services etc.
        mavenCentral()  // General repository
        // Add other repositories if needed (e.g., JitPack)
        // maven { url = uri("https://jitpack.io") }
    }
}

// Task to clean the project build directories
tasks.register("clean", Delete::class) {
    delete(rootProject.buildDir)
}

