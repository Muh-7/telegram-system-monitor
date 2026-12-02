# Telegram Systemd Service Monitor

A Bash-based Linux system monitoring tool that collects systemd service information, classifies services by their status, generates detailed reports, manages report history, and sends summary notifications through a Telegram bot.

## Overview

The Telegram Systemd Service Monitor automates the process of inspecting system services on a Linux system.

Instead of manually checking service states using `systemctl`, this script collects service information, organizes it into categories, generates a timestamped report, and sends a summary to Telegram.

The project was developed to practice and apply Linux system administration, Bash scripting, process automation, and Telegram Bot API integration.

## Features

- Collect systemd service information.
- Classify services according to their systemd state.
- Count enabled, disabled, static, masked, and enabled-runtime services.
- Detect failed systemd services.
- Generate detailed timestamped text reports.
- Automatically keep the latest two reports.
- Remove older reports to manage disk usage.
- Send service statistics to a Telegram chat.
- View the summary of the latest generated report.
- Provide an interactive command-line menu.

## How It Works

The script follows this workflow:

1. Collect systemd service information.
2. Classify services and calculate statistics.
3. Generate a detailed service report.
4. Rotate report files and remove old reports.
5. Send a summary notification to Telegram.

The user can also view the summary of the latest report directly from the terminal.

## Service Classification

The script collects service unit files and classifies them into the following categories:

| State | Description |
|---|---|
| `enabled` | The service is configured to start automatically during boot. |
| `disabled` | The service is not configured to start automatically. |
| `static` | The service cannot be enabled directly because it is usually started by another unit or dependency. |
| `masked` | The service is prevented from being started through systemd. |
| `enabled-runtime` | The service is enabled temporarily for the current runtime. |
| `failed` | The service is currently in a failed state according to systemd. |

The script displays the number of services in each category.

## Project Structure

```text
telegram-service-monitor/
├── tele.sh
├── README.md
└── .gitignore
```

The project is implemented in a single Bash script.

## Requirements

The following tools are required:

- Linux operating system
- Bash
- systemd
- curl
- awk
- sort

A working internet connection is required to send notifications through Telegram.

The script is intended for Linux systems that use systemd.

## Installation

Clone the repository:

```bash
git clone https://github.com/Muh-7/telegram-service-monitor.git
```

Enter the project directory:

```bash
cd telegram-service-monitor
```

Make the script executable:

```bash
chmod +x tele.sh
```

## Telegram Bot Configuration

The script uses the Telegram Bot API to send service reports.

### 1. Create a Telegram Bot

Open [BotFather](https://t.me/BotFather) in Telegram.

Create a new bot and obtain its bot token.

### 2. Get Your Chat ID

Start a conversation with your bot and obtain your Telegram chat ID.

The bot must be able to send messages to the selected chat.

### 3. Configure Environment Variables

The script reads the bot token and chat ID from environment variables.

Set them in your terminal:

```bash
export BOT_TOKEN="YOUR_TELEGRAM_BOT_TOKEN"
export CHAT_ID="YOUR_TELEGRAM_CHAT_ID"
```

Replace the example values with your actual credentials.

**Security note:** Never commit your Telegram bot token to GitHub. If a token is exposed, revoke it through BotFather and generate a new one.

## Usage

Run the script:

```bash
./tele.sh
```

The interactive menu provides three options:

```text
1) Generate & Rotate Service Report
2) View Latest Report Summary
3) Exit
```

### Option 1: Generate & Rotate Service Report

This option:

- Collects systemd service information.
- Calculates service statistics.
- Generates a detailed report.
- Removes old reports while keeping the latest two.
- Sends a summary notification to Telegram.

### Option 2: View Latest Report Summary

Displays the summary section of the most recently generated report.

If no report exists, the script informs the user that a report must be generated first.

### Option 3: Exit

Terminates the interactive menu.

## Report Storage

Reports are stored in:

```text
~/service_reports/
```

Each report contains a timestamp in its filename.

Example:

```text
services_report_2026-12-02_08-30-00.txt
```

A report contains:

- Enabled services
- Disabled services
- Static services
- Masked services
- Enabled-runtime services
- Summary statistics
- Number of failed services

The report directory is created automatically if it does not exist.

## Report Rotation

To prevent the report directory from growing indefinitely, the script automatically removes older reports.

Only the latest two reports are retained.

Report rotation is performed after a new report is generated.

## Telegram Notifications

After generating a report, the script sends a formatted message to Telegram.

The notification includes:

- Report date and time
- Number of enabled services
- Number of disabled services
- Number of static services
- Number of masked services
- Number of enabled-runtime services
- Number of failed services

The detailed report remains stored locally, while Telegram receives only the summary.

## Technologies Used

| Technology | Purpose |
|---|---|
| Bash | Main scripting language and workflow automation |
| systemd | Collecting and inspecting service information |
| systemctl | Querying service states |
| curl | Sending HTTP requests to the Telegram Bot API |
| Telegram Bot API | Delivering service summary notifications |
| awk | Processing command output |
| sort | Sorting reports and service names |

## Learning Objectives

This project demonstrates practical experience with:

- Bash scripting
- Shell functions and variables
- Associative arrays
- Loops and conditional statements
- Command substitution
- Process substitution
- Linux system administration
- systemd service management
- File creation and report management
- Basic automation and error handling
- HTTP requests and API integration
- Environment variables and credential management

## Limitations

- The script is designed for Linux systems using systemd.
- Telegram notifications require internet access.
- The script reports service states but does not start, stop, enable, or disable services.
- Reports are stored locally as plain text files.
- The script is intended to be executed manually through its interactive menu.

## Future Improvements

Possible future extensions include:

- Scheduling automatic report generation using cron or systemd timers.
- Adding more service states and system resource statistics.
- Supporting configurable report retention.
- Adding logging and more detailed error handling.
- Sending alerts only when failed services are detected.

## License

This project is open source. See the [LICENSE](LICENSE) file for details.
