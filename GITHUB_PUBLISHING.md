# GitHub Publishing Instructions

This guide walks you through publishing this package to GitHub as a public repository.

## Prerequisites

- GitHub account (username: charles-ensley)
- Git installed locally
- GitHub CLI (`gh`) installed (optional, but recommended)

## Step 1: Initialize Git Repository

```bash
cd high-tech-intelligence-package
git init
git add .
git commit -m "Initial commit: High-Tech Intelligence & Deal Scoring Package"
```

## Step 2: Create GitHub Repository

### Option A: Using GitHub CLI (Recommended)

```bash
gh repo create high-tech-intelligence-package \
  --public \
  --description "Salesforce package for Account Intelligence and Deal Scoring for high-tech companies" \
  --source=. \
  --remote=origin \
  --push
```

### Option B: Using GitHub Web Interface

1. **Go to GitHub**: https://github.com/new
2. **Repository Name**: `high-tech-intelligence-package`
3. **Description**: "Salesforce package for Account Intelligence and Deal Scoring for high-tech companies"
4. **Visibility**: Public
5. **DO NOT** initialize with README, .gitignore, or license (we already have these)
6. Click **Create repository**

Then connect and push:
```bash
git remote add origin https://github.com/charles-ensley/high-tech-intelligence-package.git
git branch -M main
git push -u origin main
```

## Step 3: Verify Repository Structure

After publishing, verify the repository contains:

```
high-tech-intelligence-package/
├── README.md
├── PACKAGE_SUMMARY.md
├── GITHUB_PUBLISHING.md
├── .gitignore
├── docs/
│   ├── 01-FIELD_CONFIGURATION.md
│   ├── 02-COMPONENT_SETUP.md
│   ├── 03-APEX_DOCUMENTATION.md
│   ├── 04-DEPLOYMENT.md
│   ├── 05-SAMPLE_DATA.md
│   └── 06-DEMO_SCRIPT.md
├── fields/
│   ├── Account/
│   ├── Opportunity/
│   └── Case/
├── classes/
│   ├── AccountIntelligenceHTController.cls
│   ├── DealScoringHTService.cls
│   ├── AccountSignalVisualizationController.cls
│   └── CaseIntelligenceController.cls
├── lwc/
│   ├── accountIntelligenceHT/
│   ├── accountIntelligenceHTGenerator/
│   ├── accountSignalVisualization/
│   ├── dealScorecardHT/
│   ├── dealScorecardHTGenerator/
│   └── caseIntelligence/
└── permissionsets/
    └── High_Tech_Demo_Fields.permissionset-meta.xml
```

## Step 4: Add Repository Topics

Add topics to help others discover the repository:

1. Go to repository settings
2. Scroll to "Topics"
3. Add: `salesforce`, `lightning-web-components`, `apex`, `account-intelligence`, `deal-scoring`, `high-tech`, `demo-package`, `salesforce-dx`

## Step 5: Create Release (Optional)

Create a v1.0 release:

```bash
gh release create v1.0 \
  --title "v1.0 - Initial Release" \
  --notes "Initial release of High-Tech Intelligence & Deal Scoring Package

Features:
- Account Intelligence with product usage, technical stack, and growth strategy
- Deal Scoring with 5-dimensional scoring system
- Market Signals integration (Snowflake, AWS, GitHub, Crunchbase, TechCrunch)
- Data Visualization with Tableau-style charts
- Case Intelligence for support scenarios
- Complete documentation and deployment guides"
```

## Step 6: Update README (if needed)

The README.md is already created with comprehensive information. You may want to add:

- Badges (if applicable)
- Screenshots (if you have them)
- Additional links
- License information

## Verification Checklist

- [ ] Repository is public
- [ ] All files are committed and pushed
- [ ] README.md displays correctly
- [ ] Documentation files are accessible
- [ ] Code files are properly formatted
- [ ] .gitignore is working (no unnecessary files)
- [ ] Repository topics are added
- [ ] Release is created (optional)

## Sharing the Repository

Once published, share the repository URL:
```
https://github.com/charles-ensley/high-tech-intelligence-package
```

## Future Updates

To update the repository:

```bash
git add .
git commit -m "Description of changes"
git push origin main
```

For major updates, create a new release:
```bash
gh release create v1.1 --title "v1.1 - Update Description" --notes "Release notes"
```

## Troubleshooting

### Authentication Issues

If you encounter authentication issues:

1. **Use Personal Access Token**:
   - GitHub → Settings → Developer settings → Personal access tokens
   - Create token with `repo` scope
   - Use token as password when pushing

2. **Use SSH**:
   ```bash
   git remote set-url origin git@github.com:charles-ensley/high-tech-intelligence-package.git
   ```

### Large Files

If you encounter large file issues:

- Check .gitignore is working
- Remove any large files from history if needed
- Use Git LFS if necessary (unlikely for this package)

## Support

If you need help publishing:
1. Check GitHub documentation
2. Review Git documentation
3. Consult GitHub Community Forum

---

**Repository URL**: https://github.com/charles-ensley/high-tech-intelligence-package  
**Maintainer**: Charles Ensley
