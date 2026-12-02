
#!/usr/bin/env bash


# Systemd Service Monitor - Telegram Bot


# Required environment variables:
# BOT_TOKEN and CHAT_ID

BOT_TOKEN="${BOT_TOKEN:?Please set BOT_TOKEN environment variable}"
CHAT_ID="${CHAT_ID:?Please set CHAT_ID environment variable}"

REPORT_DIR="$HOME/service_reports"
LATEST_REPORT=""

declare -A services

ENABLED=0
DISABLED=0
STATIC=0
MASKED=0
ENABLED_RUNTIME=0
FAILED=0



# Collect systemd services

collect_services() {
    services=()

    local name state preset

    if ! command -v systemctl >/dev/null 2>&1; then
        echo "Error: systemctl is not available."
        return 1
    fi

    while read -r name state preset; do
        [[ -n "$name" && -n "$state" ]] || continue

        services["$name"]="$state"

    done < <(
        systemctl list-unit-files \
            --type=service \
            --no-pager \
            --no-legend
    )

    echo "Collected ${#services[@]} services."
}



# Classify services


classify_services() {
    ENABLED=0
    DISABLED=0
    STATIC=0
    MASKED=0
    ENABLED_RUNTIME=0
    FAILED=0

    local state

    for state in "${services[@]}"; do
        case "$state" in
            enabled)
                ENABLED=$((ENABLED + 1))
                ;;
            disabled)
                DISABLED=$((DISABLED + 1))
                ;;
            static)
                STATIC=$((STATIC + 1))
                ;;
            masked)
                MASKED=$((MASKED + 1))
                ;;
            enabled-runtime)
                ENABLED_RUNTIME=$((ENABLED_RUNTIME + 1))
                ;;
        esac
    done

    FAILED=$(
        systemctl list-units \
            --type=service \
            --state=failed \
            --no-pager \
            --no-legend |
        awk 'NF { count++ } END { print count+0 }'
    )

    echo "Enabled: $ENABLED | Disabled: $DISABLED | Static: $STATIC"
    echo "Masked: $MASKED | Enabled-runtime: $ENABLED_RUNTIME | Failed: $FAILED"
}


# Print services by state


print_services_by_state() {
    local wanted_state="$1"
    local name

    for name in "${!services[@]}"; do
        if [[ "${services[$name]}" == "$wanted_state" ]]; then
            printf '%s\n' "$name"
        fi
    done | sort
}



# Write service report


write_report() {
    mkdir -p "$REPORT_DIR" || {
        echo "Error: Could not create report directory."
        return 1
    }

    local timestamp

    timestamp=$(date +"%Y-%m-%d_%H-%M-%S")

    LATEST_REPORT="${REPORT_DIR}/services_report_${timestamp}.txt"

    # Avoid overwriting a report created in the same second.
    if [[ -e "$LATEST_REPORT" ]]; then
        LATEST_REPORT="${REPORT_DIR}/services_report_${timestamp}_$$.txt"
    fi

    {
        echo "========== Service Report $(date +"%Y-%m-%d %H:%M:%S") =========="
        echo

        echo "--------- Enabled Services ---------"
        print_services_by_state "enabled"
        echo

        echo "--------- Disabled Services ---------"
        print_services_by_state "disabled"
        echo

        echo "--------- Static Services ---------"
        print_services_by_state "static"
        echo

        echo "--------- Masked Services ---------"
        print_services_by_state "masked"
        echo

        echo "--------- Enabled-runtime Services ---------"
        print_services_by_state "enabled-runtime"
        echo

        echo "--------- Summary ---------"
        echo "Enabled: $ENABLED"
        echo "Disabled: $DISABLED"
        echo "Static: $STATIC"
        echo "Masked: $MASKED"
        echo "Enabled-runtime: $ENABLED_RUNTIME"
        echo "Failed: $FAILED"

    } > "$LATEST_REPORT" || {
        echo "Error: Could not write report."
        return 1
    }

    echo "New report written: $LATEST_REPORT"
}



# Keep only the latest two reports


rotate_reports() {
    local reports=()
    local file

    shopt -s nullglob
    reports=("$REPORT_DIR"/services_report_*.txt)
    shopt -u nullglob

    if (( ${#reports[@]} <= 2 )); then
        echo "No old reports to remove."
        return
    fi

    # Report filenames contain sortable timestamps.
    mapfile -t reports < <(
        printf '%s\n' "${reports[@]}" | sort -r
    )

    for file in "${reports[@]:2}"; do
        if rm -f -- "$file"; then
            echo "Removed old report: $file"
        else
            echo "Warning: Could not remove report: $file"
        fi
    done

    echo "Report rotation completed. Kept the latest 2 reports."
}



# Send Telegram notification


send_telegram() {
    local message
    local response

    message="<b>📊 Service Report $(date '+%Y-%m-%d %H:%M:%S')</b>
<b>✅ Enabled:</b> ${ENABLED}
<b>❌ Disabled:</b> ${DISABLED}
<b>⚙️ Static:</b> ${STATIC}
<b>🚫 Masked:</b> ${MASKED}
<b>🕒 Enabled-runtime:</b> ${ENABLED_RUNTIME}
<b>⚠️ Failed:</b> ${FAILED}"

    if ! response=$(curl -fsS \
        --connect-timeout 10 \
        --max-time 20 \
        -X POST \
        "https://api.telegram.org/bot${BOT_TOKEN}/sendMessage" \
        --data-urlencode "chat_id=${CHAT_ID}" \
        --data-urlencode "text=${message}" \
        --data-urlencode "parse_mode=HTML"); then

        echo "Error: Failed to send Telegram request."
        return 1
    fi

    if [[ "$response" =~ \"ok\"[[:space:]]*:[[:space:]]*true ]]; then
        echo "Telegram alert sent successfully."
    else
        echo "Error: Telegram API returned an unsuccessful response."
        echo "$response"
        return 1
    fi
}



# Generate report and send notification


generate_and_rotate() {
    local action_time

    action_time=$(date +"%Y-%m-%d %H:%M:%S")

    echo "[$action_time] Generating service report..."

    collect_services || return 1

    classify_services

    write_report || return 1

    rotate_reports

    send_telegram
}



# View latest report summary


view_latest_summary() {
    local reports=()
    local newest

    shopt -s nullglob
    reports=("$REPORT_DIR"/services_report_*.txt)
    shopt -u nullglob

    if (( ${#reports[@]} == 0 )); then
        echo "No reports found. Generate one first (option 1)."
        return
    fi

    mapfile -t reports < <(
        printf '%s\n' "${reports[@]}" | sort -r
    )

    newest="${reports[0]}"

    echo "Latest report: $newest"
    echo

    sed -n '/--------- Summary ---------/,$p' "$newest"
}



# Main menu


main_menu() {
    PS3="Choose an option (1-3): "

    select option in \
        "Generate & Rotate Service Report" \
        "View Latest Report Summary" \
        "Exit"
    do
        case "$option" in
            "Generate & Rotate Service Report")
                generate_and_rotate
                ;;
            "View Latest Report Summary")
                view_latest_summary
                ;;
            "Exit")
                echo "Goodbye!"
                break
                ;;
            *)
                echo "Invalid choice, please try again."
                ;;
        esac
    done
}



# Start program


main_menu
