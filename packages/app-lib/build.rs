use std::env;
use std::ffi::OsString;
use std::path::PathBuf;
use std::process::{Command, exit};

fn main() {
    println!("cargo::rerun-if-changed=.env");
    println!("cargo::rerun-if-changed=java/gradle");
    println!("cargo::rerun-if-changed=java/src");
    println!("cargo::rerun-if-changed=java/build.gradle.kts");
    println!("cargo::rerun-if-changed=java/settings.gradle.kts");
    println!("cargo::rerun-if-changed=java/gradle.properties");

    set_env();
    build_java_jars();
}

fn set_env() {
    for (var_name, var_value) in
        dotenvy::dotenv_iter().into_iter().flatten().flatten()
    {
        if var_name == "DATABASE_URL" {
            // The sqlx database URL is a build-time detail that should not be exposed to the crate
            continue;
        }

        println!("cargo::rustc-env={var_name}={var_value}");
    }
}

fn build_java_jars() {
    let out_dir =
        dunce::canonicalize(PathBuf::from(env::var_os("OUT_DIR").unwrap()))
            .unwrap();

    println!(
        "cargo::rustc-env=JAVA_JARS_DIR={}",
        out_dir.join("java/libs").display()
    );

    let gradle_path = dunce::canonicalize(
        #[cfg(target_os = "windows")]
        "java\\gradlew.bat",
        #[cfg(not(target_os = "windows"))]
        "java/gradlew",
    )
    .unwrap();

    let mut build_dir_str = OsString::from("-Dorg.gradle.project.buildDir=");
    build_dir_str.push(out_dir.join("java"));

    #[cfg(target_os = "windows")]
    let mut command = {
        // Windows cannot launch a .bat file directly with CreateProcess.
        // Run the Gradle wrapper through cmd.exe and `call` so its exit code
        // is propagated back to Cargo.
        let mut command = Command::new("cmd.exe");
        command.args(["/D", "/C", "call"]).arg(gradle_path);
        command
    };
    #[cfg(not(target_os = "windows"))]
    let mut command = Command::new(gradle_path);

    // The launcher only needs the shaded agent jar. Gradle's lifecycle `build`
    // task also runs `check` (including Spotless formatting), which is not
    // required to package the app and can block builds on formatting-only
    // violations. Run the artifact task directly; Gradle checks remain
    // available as separate tasks for development and CI.
    let exit_status = command
        .arg(build_dir_str)
        .arg("shadowJar")
        .arg("--no-daemon")
        .arg("--console=rich")
        .current_dir(dunce::canonicalize("java").unwrap())
        .status()
        .expect("Failed to wait on Gradle build");

    if !exit_status.success() {
        println!("cargo::error=Gradle build failed with {exit_status}");
        exit(exit_status.code().unwrap_or(1));
    }
}
