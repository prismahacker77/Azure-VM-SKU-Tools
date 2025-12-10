# Get-AzureVMDetailed.ps1
# Query Azure VM SKUs by type and region with detailed specifications

# Display VM Type menu
Write-Host "`nAzure VM SKU Query Tool (Detailed)" -ForegroundColor Cyan
Write-Host "==================================`n" -ForegroundColor Cyan

Write-Host "Select VM Type:" -ForegroundColor Yellow
Write-Host "1. General purpose"
Write-Host "2. Compute optimized"
Write-Host "3. Memory optimized"
Write-Host "4. Storage optimized"
Write-Host "5. GPU accelerated"
Write-Host "6. FPGA accelerated"
Write-Host ""

$vmTypeChoice = Read-Host "Enter your choice (1-6)"

# Map VM type selection to Azure VM series prefixes
switch ($vmTypeChoice) {
    "1" {
        $seriesPrefixes = @('Standard_A', 'Standard_B', 'Standard_D')
        $vmTypeName = "General Purpose"
    }
    "2" {
        $seriesPrefixes = @('Standard_F')
        $vmTypeName = "Compute Optimized"
    }
    "3" {
        $seriesPrefixes = @('Standard_E', 'Standard_M')
        $vmTypeName = "Memory Optimized"
    }
    "4" {
        $seriesPrefixes = @('Standard_L')
        $vmTypeName = "Storage Optimized"
    }
    "5" {
        $seriesPrefixes = @('Standard_NC', 'Standard_ND', 'Standard_NV')
        $vmTypeName = "GPU Accelerated"
    }
    "6" {
        $seriesPrefixes = @('Standard_NP')
        $vmTypeName = "FPGA Accelerated"
    }
    default {
        Write-Host "Invalid choice. Defaulting to General Purpose." -ForegroundColor Red
        $seriesPrefixes = @('Standard_A', 'Standard_B', 'Standard_D')
        $vmTypeName = "General Purpose"
    }
}

# Prompt for Azure region
Write-Host "`nEnter Azure Region (programmatic name):" -ForegroundColor Yellow
Write-Host "Examples: eastus, westus2, centralus, westeurope" -ForegroundColor Gray
$region = Read-Host "Region"

# Prompt for restriction filter
Write-Host "`nDo you want to see RESTRICTED VMs? (Yes/No):" -ForegroundColor Yellow
Write-Host "Yes = Show only restricted VMs | No = Show only available VMs" -ForegroundColor Gray
$showRestricted = Read-Host "Choice"

# Build the query filter for VM series
# This creates a JMESPath filter that checks if the name starts with any of the prefixes
$filterConditions = $seriesPrefixes | ForEach-Object { "starts_with(name, '$_')" }
$seriesFilter = $filterConditions -join " || "

# Add restriction filter based on user choice
if ($showRestricted -ieq "Yes" -or $showRestricted -ieq "Y") {
    # Show only restricted VMs (where restrictions array has content)
    $filter = "($seriesFilter) && restrictions && length(restrictions) > ``0``"
    $filterType = "RESTRICTED"
    Write-Host "`nQuerying Azure for RESTRICTED $vmTypeName VMs in region: $region..." -ForegroundColor Green
} else {
    # Show only available VMs (where restrictions array is null or empty)
    $filter = "($seriesFilter) && (!restrictions || length(restrictions) == ``0``)"
    $filterType = "AVAILABLE"
    Write-Host "`nQuerying Azure for AVAILABLE $vmTypeName VMs in region: $region..." -ForegroundColor Green
}

# Execute Azure CLI command with detailed specifications
# Extract vCPUs, Memory, and Network capabilities from the capabilities array
$query = "[?$filter].{Name:name, vCPUs:capabilities[?name=='vCPUs'].value | [0], MemoryGB:capabilities[?name=='MemoryGB'].value | [0], MaxNICs:capabilities[?name=='MaxNetworkInterfaces'].value | [0], AccelNet:capabilities[?name=='AcceleratedNetworkingEnabled'].value | [0], Architecture:capabilities[?name=='CpuArchitectureType'].value | [0], Family:family, Restrictions:restrictions[].type | join(', ', @) || 'None'}"

# Get results as JSON, sort them, then display as table
$results = az vm list-skus --location $region --all --resource-type virtualMachines `
    --query $query `
    --output json | ConvertFrom-Json

# Sort by vCPUs (ascending), then by MemoryGB (ascending)
# Convert string values to numbers for proper numeric sorting
$results | ForEach-Object {
    $_.vCPUs = [int]$_.vCPUs
    $_.MemoryGB = [int]$_.MemoryGB
    $_
} | Sort-Object vCPUs, MemoryGB | Select-Object Name, Restrictions, vCPUs, MemoryGB, MaxNICs, AccelNet, Architecture | Format-Table -AutoSize
