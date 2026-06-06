# Contributing Guide

Thank you for contributing to the Production Intelligence Platform!

## Development Setup

1. **Fork and clone the repository**
   ```bash
   git clone https://github.com/your-username/production-intelligence-platform.git
   cd production-intelligence-platform
   ```

2. **Run setup script**
   ```bash
   ./setup.sh  # Linux/macOS
   # or
   .\setup.ps1  # Windows
   ```

3. **Start development environment**
   ```bash
   make dev-backend   # Terminal 1
   make dev-frontend  # Terminal 2
   ```

## Code Style

### Java (Backend)
- Follow [Google Java Style Guide](https://google.github.io/styleguide/javaguide.html)
- Use Lombok annotations to reduce boilerplate
- Write meaningful variable and method names
- Add JavaDoc for public APIs
- Keep methods under 50 lines when possible

### TypeScript/React (Frontend)
- Use functional components with hooks
- Follow [Airbnb React Style Guide](https://github.com/airbnb/javascript/tree/master/react)
- Use TypeScript strict mode
- Prefer const over let
- Use meaningful component and variable names

## Testing

### Backend Tests
```bash
cd backend
mvn test
```

### Frontend Tests
```bash
cd frontend
npm test
```

## Pull Request Process

1. Create a feature branch
   ```bash
   git checkout -b feature/your-feature-name
   ```

2. Make your changes and commit
   ```bash
   git add .
   git commit -m "feat: add new feature"
   ```

3. Push and create PR
   ```bash
   git push origin feature/your-feature-name
   ```

4. Ensure CI passes
5. Request review from maintainers

## Commit Message Format

Follow [Conventional Commits](https://www.conventionalcommits.org/):

```
<type>(<scope>): <subject>

<body>

<footer>
```

**Types:**
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation
- `style`: Formatting
- `refactor`: Code restructuring
- `test`: Adding tests
- `chore`: Maintenance

**Examples:**
```
feat(backend): add deployment safety analyzer
fix(frontend): resolve login redirect issue
docs: update README with setup instructions
```

## Questions?

Open an issue or reach out to the maintainers.
