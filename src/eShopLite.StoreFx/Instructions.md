---

# LEGACY APP MODERNIZATION WITH GITHUB COPILOT (.NET 10 | VISUAL STUDIO 2026)

---

# Lab Objectives

After completing this lab, you will be able to:

* Verify GitHub Copilot is enabled in **Visual Studio 2026**
* Use **Modernize (right-click)** and @Modernize to start upgrades
* Understand the **modernization workflow artifacts**

  * assessment.md
  * plan.md
  * tasks.md
* Customize modernization plans for real-world scenarios
* Use **Copilot Agent mode** for iterative upgrades and fixes
* Upgrade a legacy app from **.NET Framework 4.8 → .NET 10**
* Modernize architecture using current .NET practices
* Generate deployment artifacts
* Deploy applications to Azure using **azd**

---

# Requirements

* Visual Studio 2026 with **GitHub Copilot enabled**
* GitHub account with Copilot access
* .NET Framework 4.8 (source application)
* .NET 10 SDK
* Azure subscription
* Azure CLI
* Azure Developer CLI (`azd`)
* Optional: Docker Desktop

> ⚠️ **Important**
>
> This lab uses the **GitHub Copilot App Modernization agent workflow**.
> The older **.NET Upgrade Assistant is deprecated and not used**.

---

# Exercise 1: Setup and Validate Environment

---

## Task 1: Verify GitHub Copilot in Visual Studio 2026

1. Open **Visual Studio Installer**
2. Select your VS 2026 installation → **Modify**
3. Ensure **GitHub Copilot** is selected
4. Launch Visual Studio

---

## Task 2: Sign in to GitHub

1. Click **Sign In (top-right corner)**
2. Select **GitHub**
3. Complete browser authentication
4. Confirm Copilot is active

---

## Task 3: Open the Solution

1. Click **Open a Project or Solution**
2. Navigate to:

```
C:\LabFiles\App-Modernization-GHCP\
```

3. Open:

```
eShopLiteFX.sln
```

---

## Task 4: Run the Existing Application

1. Build:

```
Build > Build Solution
```

2. Run:

```
Debug > Start Without Debugging
```

3. Verify the application loads in browser

> 💡 Always validate the baseline before modernization

---

# Exercise 2: Start Modernization Workflow

---

## Task 1: Launch Modernization

### Option 1 (Recommended)

* Right-click **Solution Explorer → Modernize**

### Option 2 (Chat)

```text
@Modernize upgrade this solution from .NET Framework 4.8 to .NET 10
```

---

## Task 2: Provide Modernization Inputs

When prompted:

* Target version → **.NET 10**
* Branch strategy → **Create new branch**
* Mode → **Guided**

> 🎯 Instructor Note
> We are targeting **.NET 10** to align with latest runtime and enterprise modernization patterns.

---

## Task 3: Understand Workflow Artifacts

Copilot creates:

```
.github/upgrades/{scenarioId}/
```

### Key Files

| File          | Purpose                          |
| ------------- | -------------------------------- |
| assessment.md | Issues, blockers, dependencies   |
| plan.md       | Upgrade + modernization strategy |
| tasks.md      | Step-by-step execution           |

> 🔥 This is the **core of the new modernization workflow**

---

# Exercise 3: Review Assessment & Plan

---

## Task 1: Review Assessment

Open:

```
.github/upgrades/{scenarioId}/assessment.md
```

Review:

* Breaking changes
* Deprecated APIs
* Dependency issues
* Compatibility risks

---

## Task 2: Generate Plan

In Copilot Chat:

```text
Proceed to planning. Include modernization recommendations for UI, data access, and deployment readiness for .NET 10.
```

---

## Task 3: Enhance Plan (Real-World Scenario)

Add:

```markdown
- Modernize UI from MVC to Blazor
  - Recreate components
  - Maintain functionality
  - Fix routing/navigation
  - Remove obsolete MVC code

- Replace SQL Express with SQLite
  - Update connection string
  - Update DbContext
  - Create SQLite DB
  - Migrate schema and data
```

> ⚠️ Do NOT remove dependent steps unless understood

---

# Exercise 4: Execute Modernization (Agent Mode)

---

## Task 1: Start Execution

```text
Proceed to execution and start applying the plan task by task.
```

---

## Task 2: Monitor Tasks

Open:

```
tasks.md
```

Observe:

* Execution steps
* File changes
* Git commits
* Validation checkpoints

---

## Task 3: Handle Failures (Expected Behavior)

Use prompts:

```text
Fix the errors and continue the upgrade process
```

```text
Resolve build issues and proceed
```

```text
Validate migration and complete remaining steps
```

> 💡 Copilot iterates — failures are normal

---

## Task 4: Use VS 2026 Agent Capabilities

Copilot Agent can:

* Analyze full solution
* Track references across files
* Refactor multi-project code

> 💡 Useful for:

* Namespace fixes
* Dependency updates
* API migration

---

## Task 5: Validate Upgraded Application

1. Build solution
2. Run application
3. Verify:

* App loads
* Pages function
* Data operations work
* Images render correctly
* No runtime errors

---

# Exercise 5: Architecture Modernization (.NET 10 Best Practices)

---

## Task 1: Run Modernization Prompt

```text
The application has been upgraded to .NET 10. Now modernize the architecture using current .NET 10 best practices including dependency injection, async patterns, configuration cleanup, SQLite migration, namespace consistency, and replacement of obsolete APIs.
```

---

## Expected Improvements

### Namespace Cleanup

* Standard naming conventions
* Remove legacy namespaces

### Dependency Injection

* Use `Microsoft.Extensions.DependencyInjection`

### Async/Await

* Replace blocking calls

### SQLite Migration

* Replace SQL Express
* Update EF Core provider

### Remove Legacy Code

* Deprecated APIs
* Obsolete libraries

---

# Exercise 6: UI Modernization (Optional Advanced)

---

## Task: Convert to Blazor (.NET 10)

```text
Convert the existing ASP.NET MVC pages to Blazor components using ASP.NET Core 10 patterns while preserving functionality and fixing routing issues.
```

---

## Validate

* Pages render correctly
* Navigation works
* Static assets load
* No blank screens

---

# Exercise 7: Generate Deployment Artifacts

---

## Task: Generate Artifacts

```text
Generate deployment artifacts for this modernized .NET 10 application including Docker support and Azure deployment configuration.
```

---

## Expected Output

* Dockerfile
* azd templates
* Infrastructure definitions
* Deployment scripts
* README

---

# Exercise 8: Deploy to Azure (azd)

---

## Task: Deploy Application

```text
Help me deploy this application to Azure using azd. Validate region, quota, and generate deployment workflow.
```

---

## Steps

1. Initialize:

```bash
azd init
```

2. Deploy:

```bash
azd up
```

3. Select:

* Subscription
* Region (e.g., eastus2)

4. Wait 5–10 minutes

---

## Validate Deployment

* Open Azure URL
* Verify app is running

---

# Troubleshooting Tips

---

### Build Failures

```text
Identify .NET 10 compatibility issues and fix them
```

---

### Package Issues

```text
Update all dependencies to versions compatible with .NET 10
```

---

### Runtime Issues

```text
Fix runtime errors and validate application startup
```

---

# Key Takeaways

---

### 🔹 Modernization is AI-driven

* Not wizard-based
* Not manual-heavy
* **Agent workflow-driven**

---

### 🔹 3 Files Drive Everything

* `assessment.md`
* `plan.md`
* `tasks.md`

---

### 🔹 Iteration is Expected

* Fail → Fix → Continue
* Guided by Copilot

---

### 🔹 Clear Separation

| Stage    | Tool              |
| -------- | ----------------- |
| Upgrade  | Copilot Modernize |
| Refactor | Copilot Agent     |
| Deploy   | Copilot + azd     |

---

### 🔹 Real Enterprise Value

* Faster modernization
* Reduced manual effort
* Consistent upgrades
* Cloud-ready architecture

---

# Instructor Closing Line (Use This)

> “This is not just upgrading code anymore — this is **AI-driven modernization workflow**, where assessment, planning, execution, and deployment are all guided by Copilot.”

---

## ✅ Next Steps (I can help you with)

* Convert this into **40–60 slide enterprise PPT**
* Add **Microsoft-style architecture diagrams**
* Add **demo script with timing**
* Add **speaker notes (3–4 paragraphs per slide)**

Just tell me 👍
