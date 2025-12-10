# Azure VM SKU Tools

A collection of PowerShell scripts to query and analyze Azure Virtual Machine SKUs by type, region, and availability status. These tools help Azure administrators and architects quickly identify available VM sizes and their specifications for capacity planning and deployment decisions.

## Prerequisites

- **Azure CLI** installed and configured ([Install Guide](https://docs.microsoft.com/en-us/cli/azure/install-azure-cli))
- **PowerShell** 5.1 or higher (PowerShell Core 7+ recommended)
- Active Azure subscription with appropriate permissions

## Scripts Overview

### 1. Get-AzureVMSkus.ps1

A streamlined script for querying Azure VM SKUs with filtering capabilities.

**Features:**
- Interactive menu for selecting VM types (General Purpose, Compute Optimized, Memory Optimized, etc.)
- Filter by Azure region
- Toggle between restricted and available VMs
- Displays: Name, Region, Family, and Restrictions

**Use Case:** Quick availability checks and restriction analysis for specific VM series in a region.

### 2. Get-AzureVMDetailed.ps1

An enhanced version providing detailed hardware specifications for capacity planning.

**Features:**
- All features from Get-AzureVMSkus.ps1
- Detailed hardware specifications including:
  - vCPUs (Virtual CPU cores)
  - Memory (in GB)
  - Maximum Network Interfaces
  - Accelerated Networking support
  - CPU Architecture (x64 or Arm64)
- Results sorted by vCPU and Memory in ascending order
- Clean, organized column layout

**Use Case:** Detailed capacity planning, cost optimization, and architectural decision-making.

## Usage

### Basic Execution

```powershell
# Run the basic SKU query tool
./Get-AzureVMSkus.ps1

# Run the detailed SKU query tool
./Get-AzureVMDetailed.ps1
```

### Interactive Prompts

Both scripts guide you through:

1. **Select VM Type** - Choose from 6 VM categories:
   - General purpose (A, B, D series)
   - Compute optimized (F series)
   - Memory optimized (E, M series)
   - Storage optimized (L series)
   - GPU accelerated (NC, ND, NV series)
   - FPGA accelerated (NP series)

2. **Enter Region** - Specify Azure region (e.g., `eastus`, `westus2`, `centralus`)

3. **Filter Restrictions** - Choose to view:
   - **Yes** - Show only VMs with restrictions (quota, zone, or capacity limitations)
   - **No** - Show only available VMs without restrictions

### Example Workflow

```powershell
PS> ./Get-AzureVMDetailed.ps1

Azure VM SKU Query Tool (Detailed)
==================================

Select VM Type:
1. General purpose
2. Compute optimized
...

Enter your choice (1-6): 1

Enter Azure Region (programmatic name):
Region: eastus

Do you want to see RESTRICTED VMs? (Yes/No):
Choice: No

Querying Azure for AVAILABLE General Purpose VMs in region: eastus...
```

## Output Examples

### Get-AzureVMSkus.ps1
Displays basic SKU information with restrictions status.

### Get-AzureVMDetailed.ps1
Provides comprehensive specifications sorted by capacity:

| Name | Restrictions | vCPUs | MemoryGB | MaxNICs | AccelNet | Architecture |
|------|--------------|-------|----------|---------|----------|--------------|
| Standard_B1s | None | 1 | 1 | 2 | False | x64 |
| Standard_D2s_v5 | None | 2 | 8 | 2 | True | x64 |
| Standard_Dps_v5 | None | 2 | 8 | 2 | True | Arm64 |

## Understanding the Output

- **Name** - Azure VM SKU name (e.g., Standard_D4s_v5)
- **Restrictions** - Any limitations (None, Zone, or Quota restrictions)
- **vCPUs** - Number of virtual CPU cores
- **MemoryGB** - RAM in gigabytes (whole numbers)
- **MaxNICs** - Maximum network interface cards supported
- **AccelNet** - Accelerated Networking capability (True/False)
- **Architecture** - CPU architecture (x64 or Arm64)

## Common Use Cases

- **Capacity Planning** - Identify available VM sizes before deployment
- **Cost Optimization** - Compare specifications to right-size workloads
- **Restriction Analysis** - Find regions where specific SKUs are available
- **ARM64 Migration** - Identify ARM64 instances for cost-efficient containerized workloads
- **Network Planning** - Verify network interface and accelerated networking support

## Tips

- Use **Get-AzureVMSkus.ps1** for quick availability checks
- Use **Get-AzureVMDetailed.ps1** when comparing specifications for sizing decisions
- Filter by "Available" (No) to see only unrestricted VMs for immediate deployment
- ARM64 instances typically offer better price-performance but require compatible software

## Contributing

Contributions, issues, and feature requests are welcome! Feel free to check the issues page or submit a pull request.

## License

This project is provided as-is for use by the Azure community.

---

**Happy Azure architecting!** We hope these tools help streamline your VM planning and deployment workflows. If you find them useful, consider giving this repo a star!
