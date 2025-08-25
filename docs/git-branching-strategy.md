# Git-Branching-Strategie für Business Central Todo App

## Überblick

Diese Dokumentation definiert die Git-Branching-Strategie für die Business Central Todo App Entwicklung. Wir verwenden eine modifizierte Git Flow Strategie, die speziell auf Business Central AL-Entwicklung angepasst ist.

## 🌳 Branch-Struktur

### Main Branches

#### `main`
- **Zweck**: Produktionsreife Releases
- **Schutz**: Protected branch mit required reviews
- **Merges**: Nur von `release/*` und `hotfix/*` branches
- **Naming**: `main`

#### `develop`
- **Zweck**: Haupt-Entwicklungsbranch
- **Integration**: Alle Features werden hier integriert
- **Merges**: Von `feature/*` branches
- **Naming**: `develop`

### Supporting Branches

#### Feature Branches
- **Zweck**: Entwicklung neuer Features und User Stories
- **Basis**: `develop`
- **Merge Ziel**: `develop`
- **Naming Convention**: `feature/[epic-name]/[user-story-id]`
- **Lebensdauer**: Kurz (1-2 Sprints)

**Beispiele**:
```
feature/data-model/us-1-1-todo-base-model
feature/ui-development/us-2-1-task-list-view
feature/business-logic/us-3-1-task-management
feature/integration/us-4-1-role-center-integration
```

#### Release Branches
- **Zweck**: Release-Vorbereitung und Stabilisierung
- **Basis**: `develop`
- **Merge Ziel**: `main` und `develop`
- **Naming Convention**: `release/v[major].[minor].[patch]`
- **Lebensdauer**: 1-2 Wochen

**Beispiele**:
```
release/v1.0.0
release/v1.1.0
release/v2.0.0
```

#### Hotfix Branches
- **Zweck**: Kritische Bugfixes in Production
- **Basis**: `main`
- **Merge Ziel**: `main` und `develop`
- **Naming Convention**: `hotfix/[issue-number]-[short-description]`
- **Lebensdauer**: Sehr kurz (1-3 Tage)

**Beispiele**:
```
hotfix/issue-123-critical-data-loss
hotfix/issue-456-performance-issue
```

## 🔄 Workflow-Prozesse

### 1. Feature-Entwicklung

#### Branch erstellen
```bash
# Von develop branch starten
git checkout develop
git pull origin develop

# Feature branch erstellen
git checkout -b feature/data-model/us-1-1-todo-base-model

# Initial push
git push -u origin feature/data-model/us-1-1-todo-base-model
```

#### Entwicklung
```bash
# Regelmäßige Commits mit aussagekräftigen Messages
git add .
git commit -m "feat(tables): implement TODO Task table with basic fields

- Add TODO Task table (50100) with primary fields
- Implement basic validation triggers
- Add primary key and secondary indexes
- Set up field data classification

Resolves: #US-1-1"

# Regelmäßig pushen
git push origin feature/data-model/us-1-1-todo-base-model
```

#### Feature abschließen
```bash
# Develop branch aktualisieren
git checkout develop
git pull origin develop

# Feature branch rebasing (optional, für saubere Historie)
git checkout feature/data-model/us-1-1-todo-base-model
git rebase develop

# Merge via Pull Request (GitHub/Azure DevOps)
# Oder direkter Merge:
git checkout develop
git merge --no-ff feature/data-model/us-1-1-todo-base-model

# Feature branch löschen
git branch -d feature/data-model/us-1-1-todo-base-model
git push origin --delete feature/data-model/us-1-1-todo-base-model
```

### 2. Release-Prozess

#### Release Branch erstellen
```bash
# Release branch von develop erstellen
git checkout develop
git pull origin develop
git checkout -b release/v1.0.0

# Version in app.json aktualisieren
# Commit der Versionsänderung
git add app.json
git commit -m "bump: version to 1.0.0"

git push -u origin release/v1.0.0
```

#### Release stabilisieren
```bash
# Nur Bugfixes und kleine Anpassungen
git add .
git commit -m "fix: correct validation logic in TODO Task table"

# Keine neuen Features!
```

#### Release abschließen
```bash
# Merge in main
git checkout main
git pull origin main
git merge --no-ff release/v1.0.0

# Tag erstellen
git tag -a v1.0.0 -m "Release version 1.0.0

Features:
- Complete TODO data model
- Basic UI pages (List, Card)
- Core business logic
- Role Center integration

Fixes:
- Validation improvements
- Performance optimizations"

# Tag pushen
git push origin v1.0.0

# Merge zurück in develop
git checkout develop
git merge --no-ff release/v1.0.0

# Release branch löschen
git branch -d release/v1.0.0
git push origin --delete release/v1.0.0

# Changes pushen
git push origin main
git push origin develop
```

### 3. Hotfix-Prozess

#### Hotfix Branch erstellen
```bash
# Hotfix von main erstellen
git checkout main
git pull origin main
git checkout -b hotfix/issue-123-critical-data-loss

# Sofortiger Push
git push -u origin hotfix/issue-123-critical-data-loss
```

#### Hotfix entwickeln
```bash
# Schnelle Lösung implementieren
git add .
git commit -m "hotfix: prevent data loss in TODO Task deletion

- Add confirmation dialog before task deletion
- Implement soft delete mechanism
- Add data recovery procedures

Fixes: #123"

git push origin hotfix/issue-123-critical-data-loss
```

#### Hotfix deployment
```bash
# Version bump (patch level)
# app.json: "1.0.0" -> "1.0.1"
git add app.json
git commit -m "bump: version to 1.0.1"

# Merge in main
git checkout main
git merge --no-ff hotfix/issue-123-critical-data-loss

# Tag erstellen
git tag -a v1.0.1 -m "Hotfix release 1.0.1

Fixes:
- Critical data loss issue (#123)"

# Merge in develop
git checkout develop
git merge --no-ff hotfix/issue-123-critical-data-loss

# Cleanup
git branch -d hotfix/issue-123-critical-data-loss
git push origin --delete hotfix/issue-123-critical-data-loss

# Push all changes
git push origin main
git push origin develop
git push origin v1.0.1
```

## 📝 Commit Message Conventions

### Format
```
<type>(<scope>): <subject>

<body>

<footer>
```

### Types
- **feat**: Neue Features
- **fix**: Bugfixes
- **docs**: Dokumentation
- **style**: Code-Formatierung
- **refactor**: Code-Umstrukturierung
- **test**: Tests hinzufügen/ändern
- **chore**: Build-Prozess, Dependencies

### Scopes (AL-spezifisch)
- **tables**: Table-Objekte
- **pages**: Page-Objekte
- **codeunits**: Codeunit-Objekte
- **permissions**: Permission Sets
- **setup**: App-Konfiguration
- **tests**: Test-Code

### Beispiele
```bash
# Feature Commit
git commit -m "feat(tables): add TODO Category table with validation

- Implement TODO Category table (50101)
- Add category validation logic
- Set up table relationships
- Configure default categories

Implements: #US-1-2"

# Bugfix Commit  
git commit -m "fix(pages): correct filter logic in TODO Task List

- Fix date filter not applying correctly
- Improve performance of status filter
- Add proper error handling

Fixes: #BUG-456"

# Documentation Commit
git commit -m "docs: update API documentation for TODO Management

- Add XML documentation for public methods
- Update README with setup instructions
- Add code examples for common scenarios"
```

## 🔒 Branch Protection Rules

### Main Branch
```yaml
Protection Rules:
  - Require pull request reviews: true
  - Required approving reviews: 2
  - Dismiss stale reviews: true
  - Require review from code owners: true
  - Require status checks: true
  - Required status checks:
    - AL Compilation
    - Unit Tests
    - Code Analysis
  - Require branches to be up to date: true
  - Include administrators: true
  - Allow force pushes: false
  - Allow deletions: false
```

### Develop Branch
```yaml
Protection Rules:
  - Require pull request reviews: true
  - Required approving reviews: 1
  - Require status checks: true
  - Required status checks:
    - AL Compilation
    - Unit Tests
  - Require branches to be up to date: true
  - Include administrators: false
  - Allow force pushes: false
  - Allow deletions: false
```

## 🤝 Pull Request Guidelines

### PR Template
```markdown
## Beschreibung
<!-- Kurze Beschreibung der Änderungen -->

## User Story/Issue
<!-- Link zur User Story oder Issue -->
Resolves: #[issue-number]

## Änderungstyp
- [ ] Bugfix
- [ ] Feature
- [ ] Breaking Change
- [ ] Dokumentation

## AL-Objekte
<!-- Liste der geänderten/neuen AL-Objekte -->
- [ ] Tables: [Liste]
- [ ] Pages: [Liste]  
- [ ] Codeunits: [Liste]
- [ ] Other: [Liste]

## Checkliste
- [ ] Code kompiliert ohne Errors/Warnings
- [ ] Unit Tests geschrieben und bestanden
- [ ] Code-Guidelines befolgt
- [ ] Documentation aktualisiert
- [ ] Breaking Changes dokumentiert

## Screenshots
<!-- Falls UI-Änderungen -->

## Testing Notes
<!-- Spezielle Test-Anweisungen -->
```

### Review-Kriterien
1. **Funktionalität**: Code erfüllt Anforderungen
2. **Code Quality**: Clean Code Prinzipien befolgt
3. **AL Standards**: Business Central Best Practices
4. **Testing**: Ausreichende Test-Abdeckung
5. **Documentation**: Code und Änderungen dokumentiert
6. **Performance**: Keine Performance-Regressionen

## 📊 Branch-Metriken und Monitoring

### Wichtige Metriken
- **Lead Time**: Zeit von Feature-Start bis Deployment
- **Cycle Time**: Zeit von erstem Commit bis Merge
- **Deployment Frequency**: Wie oft wird deployed
- **Mean Time to Recovery**: Zeit bis Hotfix deployed

### Monitoring Tools
- GitHub Insights für Branch-Aktivität
- Pull Request-Statistiken
- Code Coverage Reports
- AL Code Analysis Reports

## 🚨 Troubleshooting

### Häufige Probleme

#### Merge Konflikte
```bash
# Conflict resolution
git checkout feature/branch-name
git pull origin develop
# Resolve conflicts manually
git add .
git commit -m "resolve: merge conflicts with develop"
git push origin feature/branch-name
```

#### Versehentlicher Commit auf falschen Branch
```bash
# Move commit to correct branch
git log --oneline -n 5  # Find commit hash
git checkout correct-branch
git cherry-pick [commit-hash]
git checkout wrong-branch
git reset --hard HEAD~1  # Remove commit from wrong branch
```

#### Lost Commits
```bash
# Find lost commits
git reflog
git checkout [commit-hash]
git checkout -b recovery-branch
# Create PR to merge back
```

## 🔧 Git Hooks

### Pre-commit Hook
```bash
#!/bin/bash
# .git/hooks/pre-commit

# AL Code Compilation Check
echo "Running AL compilation check..."
if ! alc.exe compile; then
    echo "❌ AL compilation failed. Commit aborted."
    exit 1
fi

# Code Analysis
echo "Running AL code analysis..."
if ! alc.exe analyze; then
    echo "❌ Code analysis failed. Commit aborted."
    exit 1
fi

echo "✅ Pre-commit checks passed."
```

### Commit-msg Hook
```bash
#!/bin/bash
# .git/hooks/commit-msg

# Check commit message format
commit_regex='^(feat|fix|docs|style|refactor|test|chore)(\(.+\))?: .{1,50}'

if ! grep -qE "$commit_regex" "$1"; then
    echo "❌ Invalid commit message format."
    echo "Format: type(scope): subject"
    echo "Example: feat(tables): add TODO Task table"
    exit 1
fi

echo "✅ Commit message format valid."
```

## 📚 Weiterführende Ressourcen

- [Git Flow Cheatsheet](https://danielkummer.github.io/git-flow-cheatsheet/)
- [Conventional Commits](https://www.conventionalcommits.org/)
- [GitHub Flow](https://guides.github.com/introduction/flow/)
- [AL Development Best Practices](docs/al-best-practices.md)

---

**Version**: 1.0  
**Letzte Aktualisierung**: August 2025  
**Autor**: Business Central Development Team

## Anhang: Quick Reference

### Häufige Kommandos
```bash
# Neues Feature starten
git checkout develop && git pull && git checkout -b feature/epic/story

# Feature abschließen  
git checkout develop && git merge --no-ff feature/epic/story

# Release starten
git checkout develop && git checkout -b release/v1.0.0

# Hotfix starten
git checkout main && git checkout -b hotfix/issue-123

# Status prüfen
git status && git log --oneline -10

# Remote branches anzeigen
git branch -r

# Cleanup lokale branches
git branch -d $(git branch --merged | grep -v "main\|develop")
```
