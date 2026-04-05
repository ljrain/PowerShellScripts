<#
.SYNOPSIS
Creates a genealogy-friendly folder structure under a "Family History" root folder,
optimized for both humans and AI agents.

.PARAMETER RootPath
Path to your existing "Family History" folder.
Example: "C:\Users\YourName\OneDrive\Family History"

.PARAMETER CreateTemplates
If set, creates starter README and template markdown files.

.EXAMPLE
.\New-FamilyHistoryStructure.ps1 -RootPath "$env:OneDrive\Family History" -CreateTemplates
#>

param(
    [Parameter(Mandatory = $true)]
    [string]$RootPath,

    [switch]$CreateTemplates
)

function Ensure-Folder {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) {
        New-Item -ItemType Directory -Path $Path | Out-Null
    }
}

function Ensure-File {
    param(
        [string]$Path,
        [string]$Content
    )
    if (-not (Test-Path -LiteralPath $Path)) {
        $dir = Split-Path -Parent $Path
        if ($dir) { Ensure-Folder -Path $dir }
        Set-Content -LiteralPath $Path -Value $Content -Encoding UTF8
    }
}

# Normalize and validate root
$resolvedPath = Resolve-Path -LiteralPath $RootPath -ErrorAction SilentlyContinue
$RootPath = if ($resolvedPath) { $resolvedPath.Path } else { $RootPath }
Ensure-Folder -Path $RootPath

# Define folder structure
$folders = @(
    "00_README & GUIDES",
    "01_PEOPLE",
    "02_FAMILIES",
    "03_SOURCES",
    "04_NARRATIVES & JOURNALS",
    "05_MEDIA",
    "06_RESEARCH & WORKING FILES",
    "07_TIMELINES & MAPS",
    "08_SHARING & PUBLISHED",
    "99_ARCHIVE",

    # 03_SOURCES subfolders
    "03_SOURCES\Vital_Records\Birth",
    "03_SOURCES\Vital_Records\Marriage",
    "03_SOURCES\Vital_Records\Death",
    "03_SOURCES\Immigration_and_Naturalization",
    "03_SOURCES\Census_and_Residency",
    "03_SOURCES\Military",
    "03_SOURCES\Church_and_Religious",
    "03_SOURCES\Newspapers_and_Obituaries",
    "03_SOURCES\Funeral_Cards_and_Memorials",
    "03_SOURCES\Legal_and_Land",

    # 04_NARRATIVES & JOURNALS subfolders
    "04_NARRATIVES & JOURNALS\Personal_Memoirs",
    "04_NARRATIVES & JOURNALS\Interview_Transcripts",
    "04_NARRATIVES & JOURNALS\Oral_History_Summaries",
    "04_NARRATIVES & JOURNALS\Letters_and_Diaries",
    "04_NARRATIVES & JOURNALS\Narrative_Essays",

    # 05_MEDIA subfolders
    "05_MEDIA\Photos\Identified",
    "05_MEDIA\Photos\Partially_Identified",
    "05_MEDIA\Photos\Unidentified",
    "05_MEDIA\Audio\Interviews",
    "05_MEDIA\Video",

    # 06_RESEARCH & WORKING FILES subfolders
    "06_RESEARCH & WORKING FILES\Hypotheses",
    "06_RESEARCH & WORKING FILES\To_Verify",
    "06_RESEARCH & WORKING FILES\Conflicting_Evidence",
    "06_RESEARCH & WORKING FILES\Research_Logs",
    "06_RESEARCH & WORKING FILES\Correspondence_With_Archives",

    # 07_TIMELINES & MAPS subfolders
    "07_TIMELINES & MAPS\Individual_Timelines",
    "07_TIMELINES & MAPS\Family_Timelines",
    "07_TIMELINES & MAPS\Migration_Maps",

    # 08_SHARING & PUBLISHED subfolders
    "08_SHARING & PUBLISHED\Shared_With_Family",
    "08_SHARING & PUBLISHED\Public_Versions",
    "08_SHARING & PUBLISHED\AI_Ready_Packages"
)

# Create folders
foreach ($f in $folders) {
    Ensure-Folder -Path (Join-Path $RootPath $f)
}

Write-Host "Created folder structure under:`n$RootPath" -ForegroundColor Green

# Optional templates
if ($CreateTemplates) {
    $readmeRoot = @"
# Family History Collection

## Purpose
This folder contains genealogical research materials organized to support:
- Accurate, source-first research
- Easy sharing with family and collaborators
- AI-assisted analysis without mixing facts and memory

## Key Principles
- **03_SOURCES** contains original records (read-only truth).
- **04_NARRATIVES & JOURNALS** contains memories, interviews, and stories (clearly labeled).
- **06_RESEARCH & WORKING FILES** holds hypotheses, conflicts, and research logs.
- Person and family summaries live in **01_PEOPLE** and **02_FAMILIES**.

## Status Labels
- **CONFIRMED**: supported by direct sources
- **UNVERIFIED**: not yet supported by sources
- **HYPOTHESIS**: reasoned but not proven

## File Naming (recommended)
`YYYY-MM-DD_PersonName_RecordType_Location_Source.ext`
Example: `1912-06-14_Rainaldi_John_BirthCertificate_Naples_Italy.pdf`
"@

    $naming = @"
# Naming Conventions

## Files (recommended)
`YYYY-MM-DD_PersonName_RecordType_Location_Source.ext`

Examples:
- 1930-04-10_Rainaldi_John_Census_USA_Philadelphia.png
- 1968-11-02_Smith_Maria_DeathCertificate_PA_Allegheny.pdf

## People folders
`Surname_Given_YYYY-YYYY` when possible
Example: `Rainaldi_John_1887-1952`

If unknown:
- `Rainaldi_John_Unknown-1952`
- `Rainaldi_Unknown_1887-Unknown`
"@

    $privacy = @"
# Privacy and Sharing Notes

## Sensitive Data
Consider restricting:
- Living persons (birthdates, addresses, contact details)
- Adoption, medical, or legal matters
- Financial details

## Sharing
Use **08_SHARING & PUBLISHED** for curated sets to share.
Keep originals and working hypotheses out of public folders.
"@

    $sourceTypes = @"
# Source Types Explained

- **Original Source**: birth certificate, marriage record, naturalization, etc.
- **Derivative Source**: transcription, index entry, compiled record
- **Narrative**: memory-based story, interview summaries (not proof)
- **Analysis**: your conclusions that cite sources

Always keep originals in **03_SOURCES** and analysis in **01_PEOPLE/02_FAMILIES**.
"@

    $statusLegend = @"
# Research Status Legend

## CONFIRMED
Supported by one or more reliable sources (preferably original).

## UNVERIFIED
Mentioned in narrative, family memory, or unsourced notes.

## HYPOTHESIS
A reasonable conclusion, but still missing the key record(s).

## OPEN RESEARCH ITEM
A question that needs a record search, contact, or repository query.
"@

    $personTemplate = @"
# Profile Summary (Template)

## Name:
## Also Known As:
## Lifespan:
## Key Locations:

## Relationships
- Parents:
- Spouse(s):
- Children:

## Confirmed Facts (with citations)
- 

## Unverified / Hypotheses
- 

## Conflicts / Notes
- 

## Open Research Questions
- 
"@

    $researchLogTemplate = @"
# Research Log (Template)

## Date:
## Researcher:
## Focus Person/Family:
## Question:
## Where Searched (repositories/sites):
## Search Terms / Parameters:
## Results Found:
## Negative Searches (searched but not found):
## Next Steps:
"@

    Ensure-File -Path (Join-Path $RootPath "00_README & GUIDES\README_About_This_Collection.md") -Content $readmeRoot
    Ensure-File -Path (Join-Path $RootPath "00_README & GUIDES\Naming_Conventions.md") -Content $naming
    Ensure-File -Path (Join-Path $RootPath "00_README & GUIDES\Privacy_and_Sharing_Notes.md") -Content $privacy
    Ensure-File -Path (Join-Path $RootPath "00_README & GUIDES\Source_Types_Explained.md") -Content $sourceTypes
    Ensure-File -Path (Join-Path $RootPath "00_README & GUIDES\Research_Status_Legend.md") -Content $statusLegend

    Ensure-File -Path (Join-Path $RootPath "01_PEOPLE\_TEMPLATE_Profile_Summary.md") -Content $personTemplate
    Ensure-File -Path (Join-Path $RootPath "06_RESEARCH & WORKING FILES\Research_Logs\_TEMPLATE_Research_Log.md") -Content $researchLogTemplate

    Write-Host "Created starter template files." -ForegroundColor Green
}

Write-Host "Done." -ForegroundColor Green