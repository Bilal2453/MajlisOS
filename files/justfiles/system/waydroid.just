# Generated with Gemini Neon 4

# Restart the Waydroid container (pass "upgrade" to run offline upgrade)
waydroid-restart mode="":
    #!/usr/bin/env bash
    set -euo pipefail

    if [[ $EUID -ne 0 ]]; then
        echo "Error: Root privileges are required." >&2
        exit 1
    fi

    run_upgrade=false
    if [[ "{{ mode }}" == "upgrade" || "{{ mode }}" == "--upgrade" ]]; then
        run_upgrade=true
    fi

    echo "Stopping Waydroid container..."
    waydroid container stop || true
    systemctl stop waydroid-container.service

    if [[ "$run_upgrade" == true ]]; then
        echo "Applying Waydroid configuration (offline upgrade)..."
        waydroid upgrade --offline
    fi

    echo "Starting Waydroid container service..."
    systemctl start waydroid-container.service
    systemctl is-active waydroid-container.service

# Mark Android TV initial setup wizard as complete and launch home
waydroid-skip-setup:
    #!/usr/bin/env bash
    set -euo pipefail

    if [[ $EUID -ne 0 ]]; then
        echo "Error: Root privileges are required." >&2
        exit 1
    fi

    if ! waydroid status | grep -q "Container:.*RUNNING"; then
        echo "Error: Waydroid container is not running. Launch Waydroid first." >&2
        exit 1
    fi

    echo "Marking Android TV setup as complete..."
    waydroid shell -- settings put global device_provisioned 1
    waydroid shell -- settings put secure user_setup_complete 1
    waydroid shell -- settings put secure tv_user_setup_complete 1

    echo "Disabling LineageOS setup wizard..."
    waydroid shell -- pm disable-user --user 0 org.lineageos.setupwizard || true

    echo "Launching Android TV home..."
    waydroid shell -- am start -a android.intent.action.MAIN -c android.intent.category.HOME || true

# Apply MajlisOS Android TV defaults and Google TV launcher to Waydroid
waydroid-configure:
    #!/usr/bin/env bash
    set -euo pipefail

    if [[ $EUID -ne 0 ]]; then
        echo "Error: Root privileges are required." >&2
        exit 1
    fi

    if ! waydroid status | grep -q "Container:.*RUNNING"; then
        echo "Error: Waydroid container is not running. Launch Waydroid first." >&2
        exit 1
    fi

    echo "Switching default launcher to Google TV..."
    waydroid shell -- pm enable com.google.android.apps.tv.launcherx || true
    waydroid shell -- cmd role add-role-holder android.app.role.HOME com.google.android.apps.tv.launcherx || true
    waydroid shell -- pm disable-user --user 0 org.lineageos.tv.launcher || true

    echo "Applying Android TV settings..."
    waydroid shell -- settings put global device_name "MajlisOS"
    waydroid shell -- settings put secure screensaver_enabled 0
    waydroid shell -- settings put global window_animation_scale 0.5
    waydroid shell -- settings put global transition_animation_scale 0.5
    waydroid shell -- settings put global animator_duration_scale 0.5

    echo "Applying Waydroid properties..."
    sed -i '/^persist\.waydroid\.multi_windows\s*=/d; /^persist\.waydroid\.uevent\s*=/d' /var/lib/waydroid/waydroid.cfg
    printf 'persist.waydroid.multi_windows = false\n' >> /var/lib/waydroid/waydroid.cfg

    "{{ just_executable() }}" --justfile "{{ justfile() }}" waydroid-restart upgrade

# Install all .apk files from a directory into Waydroid
waydroid-install-apks apk_dir="/usr/share/waydroid-extra/apks":
    #!/usr/bin/env bash
    set -euo pipefail

    if [[ $EUID -ne 0 ]]; then
        echo "Error: Root privileges are required." >&2
        exit 1
    fi

    apk_dir="{{ apk_dir }}"
    if [[ ! -d "$apk_dir" ]]; then
        echo "Error: APK directory not found: $apk_dir" >&2
        exit 1
    fi

    if ! waydroid status | grep -q "Container:.*RUNNING"; then
        echo "Error: Waydroid container is not running. Launch Waydroid first." >&2
        exit 1
    fi

    shopt -s nullglob
    apks=("$apk_dir"/*.apk)
    if [[ ${#apks[@]} -eq 0 ]]; then
        echo "No .apk files found in $apk_dir"
        exit 0
    fi

    for apk in "${apks[@]}"; do
        apk_name=$(basename "$apk")
        tmp_apk="/home/tv/.local/share/waydroid/data/local/tmp/${apk_name}"
        size=$(stat -c %s "$apk")
        echo "Installing: ${apk_name}"
        cp "$apk" "$tmp_apk"
        chmod 0644 "$tmp_apk"
        waydroid shell -- sh -c "cmd package install -r -S ${size} < \"/data/local/tmp/${apk_name}\""
        rm -f "$tmp_apk"
    done
