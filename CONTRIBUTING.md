# Contributing to the Docker Wrapper Repository

Thank you for your interest in contributing! This document provides guidelines and instructions for contributing to the Advanced Computer Lab Docker wrapper repository.

## Getting Started

1. Fork the repository
2. Clone your fork locally
3. Create a new branch for your changes: `git checkout -b feature/your-feature-name`
4. Make your changes
5. Test locally (see below)
6. Commit with clear messages
7. Push to your fork
8. Submit a pull request

## Development Setup

```bash
# Copy example environment
cp .env.example .env

# Start services
docker-compose up -d

# Verify everything works
docker-compose ps
```

## Testing Changes

### Testing Docker Configurations

```bash
# Validate docker-compose.yml
docker-compose config

# Build images
docker-compose build --no-cache

# Start services
docker-compose up -d

# Verify services are healthy
docker-compose ps

# Check logs for errors
docker-compose logs
```

### Testing Documentation

- Read the documentation you modified
- Check for typos and clarity
- Verify all code examples work
- Test links if applicable

### Manual Testing Checklist

- [ ] Can start with `docker-compose up -d`
- [ ] All services show as running/healthy
- [ ] Frontend loads at http://localhost:3000
- [ ] Backend is accessible at http://localhost:5000
- [ ] Database is accessible and working
- [ ] API calls from frontend to backend work
- [ ] Hot reload works for both frontend and backend
- [ ] Can stop with `docker-compose down`
- [ ] Can restart with `docker-compose restart`

## Code Style and Standards

### Dockerfile Guidelines

- Use specific base image versions (not `latest`)
- Minimize layers by combining RUN commands where appropriate
- Place frequently changing commands later in the Dockerfile
- Include health checks where applicable
- Document any complex logic

Example:

```dockerfile
FROM node:12.19.0-alpine

WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production
COPY . .

EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=10s --retries=3 \
  CMD node -e "require('http').get('http://localhost:3000')"

CMD ["npm", "start"]
```

### docker-compose.yml Guidelines

- Use version 3.8 for compatibility
- Define named volumes for persistence
- Use health checks for dependent services
- Set appropriate restart policies
- Include resource limits for production
- Use environment variables via .env

### Documentation Guidelines

- Use clear, concise language
- Include code examples where relevant
- Add table of contents for longer documents
- Use headers consistently (H1, H2, H3)
- Include troubleshooting sections for user-facing docs
- Test all code examples before submitting

### Configuration Files

- Maintain examples in `.env.example`
- Never commit actual `.env` files
- Keep nginx configurations well-commented
- Use meaningful variable names

## Types of Contributions

### Bug Fixes

1. Create an issue describing the bug
2. Create a branch: `git checkout -b fix/issue-description`
3. Fix the bug with clear code
4. Test thoroughly
5. Update relevant documentation
6. Submit PR with reference to issue

### New Features

1. Discuss feature in an issue first
2. Create branch: `git checkout -b feature/feature-name`
3. Implement feature
4. Add tests/verify functionality
5. Update documentation
6. Submit PR with clear description

### Documentation Improvements

1. Identify what needs improvement
2. Create branch: `git checkout -b docs/improvement-description`
3. Make documentation changes
4. Review for clarity and accuracy
5. Submit PR

## Commit Messages

Use clear, descriptive commit messages:

```
Good:
- fix: resolve database connection timeout issue
- docs: add production deployment guide
- refactor: simplify nginx configuration
- feat: add support for custom SSL certificates

Avoid:
- update
- fix bug
- misc changes
- asdf
```

Format:
```
<type>: <subject>

<body>

<footer>
```

Types:
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation
- `style`: Code style (formatting)
- `refactor`: Code refactoring
- `perf`: Performance improvement
- `test`: Adding tests
- `chore`: Maintenance

## Pull Request Process

1. **Title**: Use clear, descriptive title following commit format
2. **Description**: Include what changed and why
3. **Related Issues**: Reference any related issues (#123)
4. **Testing**: Describe testing performed
5. **Screenshots**: Include if UI changes (rare for this repo)
6. **Documentation**: Note if docs need updates
7. **Breaking Changes**: Clearly mark if breaking

Example PR description:

```markdown
## Description
Fixes issue with MongoDB connection timeout by increasing timeout values.

## Changes
- Increased MongoDB connection timeout from 5s to 10s
- Added explicit retry logic in backend service
- Updated documentation with new environment variables

## Testing
- Tested on slow network (throttled to 3G)
- Verified connection succeeds within 10s
- Tested fallback retry behavior

## Related Issues
Fixes #45

## Checklist
- [x] Code follows project style guide
- [x] Documentation updated
- [x] Tested locally
- [x] No breaking changes
```

## Review Process

- At least one maintainer review required
- All automated checks must pass
- Discussion may be required for significant changes
- Be respectful and constructive in reviews

## Reporting Issues

When reporting bugs:

1. **Title**: Clear, concise description
2. **Environment**: 
   - OS
   - Docker version
   - Docker Compose version
3. **Steps to Reproduce**: Clear step-by-step reproduction
4. **Expected Behavior**: What should happen
5. **Actual Behavior**: What actually happens
6. **Logs**: Include relevant error logs
7. **Screenshots**: If applicable

Example issue:

```markdown
## Title
MongoDB connection fails when using non-standard port

## Environment
- OS: Windows 10
- Docker: 20.10.7
- Docker Compose: 1.29.2

## Steps to Reproduce
1. Set MONGO_PORT=27018 in .env
2. Run docker-compose up -d
3. Check backend logs

## Expected
MongoDB accessible on port 27018

## Actual
Backend logs show connection refused on port 27018

## Logs
```
Error connecting to mongodb://root:password@mongodb:27017

## Screenshots
[Screenshot of docker-compose ps showing MongoDB running]
```

## Development Workflow Example

```bash
# 1. Create issue and discuss approach

# 2. Create feature branch
git checkout -b fix/mongodb-timeout

# 3. Make changes
# Edit docker-compose.yml, update documentation, etc.

# 4. Test locally
docker-compose build --no-cache
docker-compose up -d
# Perform manual testing

# 5. Commit changes
git add .
git commit -m "fix: increase MongoDB connection timeout to handle slow networks"

# 6. Push to fork
git push origin fix/mongodb-timeout

# 7. Create pull request on GitHub
# - Reference issue
# - Describe changes
# - List testing performed

# 8. Wait for review
# - Address any requested changes
# - Push updates to same branch

# 9. Merge
# Maintainer merges PR
```

## Code Review Expectations

Reviewers will check:

1. **Correctness**: Does the change work as intended?
2. **Standards**: Does it follow project conventions?
3. **Documentation**: Is it documented properly?
4. **Testing**: Has it been tested adequately?
5. **Impact**: Does it have unintended side effects?
6. **Performance**: Does it impact performance?
7. **Security**: Are there security implications?

## Questions or Need Help?

- Check existing issues and PRs
- Review the documentation
- Create a discussion thread
- Contact project maintainers

## Recognition

Contributors will be recognized in:
- CONTRIBUTORS.md file
- Project README
- Release notes

Thank you for contributing to improve this project!

## License

By contributing, you agree that your contributions will be licensed under the same license as the project.
