# OpsAgentSecurityConfig.ps1

$ErrorActionPreference = "Stop"

# Define config file path
$file_path = "C:\Program Files\Google\Cloud Operations\Ops Agent\config\config.yaml"

# Define desired FULL config
$desired_config = @"
logging:
  receivers:
    windows_event_log:
      type: windows_event_log
      channels: ["Security"]
      render_as_xml: true
  service:
    pipelines:
      default_pipeline:
        receivers: [windows_event_log]
metrics:
  receivers:
    hostmetrics:
      type: hostmetrics
      collection_interval: 60s
    iis:
      type: iis
      collection_interval: 60s
    mssql:
      type: mssql
      collection_interval: 60s
  processors:
    metrics_filter:
      type: exclude_metrics
      metrics_pattern: []
  service:
    pipelines:
      default_pipeline:
        receivers: [hostmetrics, iis, mssql]
        processors: [metrics_filter]
"@

# Function to validate current config
function Validate-OpsAgentConfig {
    if (-not (Test-Path -Path $file_path)) {
        Write-Output "Config file not found."
        return $false
    }

    $current_content = Get-Content -Path $file_path -Raw
    if ($current_content -like '*channels: ["Security"]*' -and $current_content -like '*render_as_xml: true*' -and $current_content -like '*metrics:*') {
        Write-Output "Config already matches desired state."
        return $true
    } else {
        Write-Output "Config does not match desired state."
        return $false
    }
}

# Function to enforce desired config
function Enforce-OpsAgentConfig {
    $dir = Split-Path -Path $file_path
    if (-not (Test-Path -Path $dir)) {
        New-Item -Path $dir -ItemType Directory -Force | Out-Null
    }

    # Backup existing config
    if (Test-Path -Path $file_path) {
        $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
        $backup_path = "${file_path}.bak.$timestamp"
        Copy-Item -Path $file_path -Destination $backup_path -Force
        Write-Output "Backup created at $backup_path"
    }

    # Write desired config
    Set-Content -Path $file_path -Value $desired_config -Force -Encoding UTF8
    Write-Output "Config updated successfully."
}

# Main logic
if (-not (Validate-OpsAgentConfig)) {
    Enforce-OpsAgentConfig
} else {
    Write-Output "No changes needed."
}

exit 0