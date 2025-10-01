# GOAT 🐐 - GraphQL Offensive/Assessment Tool

**GOAT (GraphQL Assessor Tool)** is an open-source utility for analyzing and securing GraphQL APIs.  
It aims to detect misconfigurations, security risks, and performance issues in GraphQL endpoints — with an extensible design inspired by the OWASP GraphQL Security guidelines.

## What Does This Repo Do?

GOAT helps security professionals and developers assess GraphQL API security by:
- **Fetching GraphQL schemas** via introspection queries to understand API structure
- **Identifying security misconfigurations** like exposed introspection endpoints
- **Analyzing GraphQL APIs** for common vulnerabilities and security risks

Currently at **Milestone 0**, the focus is on building a solid foundation with the core introspection utility (`goat.py`) that fetches and displays GraphQL schemas from any endpoint.

---

## 🚀 Current Features

✅ **Schema Introspection** - Fetch complete GraphQL schema from any endpoint  
✅ **JSON Output** - Parse and display schema data in readable JSON format  
✅ **Error Handling** - Gracefully handle connection errors and API errors

## 🔮 Planned Features (Work in Progress)
- CLI-first design with enhanced UI (Typer + Rich)  
- Advanced schema parsing and analysis
- Security checks: query depth analysis, overfetching detection  
- Multiple report formats (JSON, HTML, CLI)  
- Modular structure for OWASP GraphQL security checks

---

## 🏃 Quick Start

### Prerequisites
```bash
pip install -r requirements.txt
```
Or manually install:
```bash
pip install requests
```

### Basic Usage
Fetch schema from a GraphQL endpoint:
```bash
python3 goat.py --url https://example.com/graphql
```

### Example Output
The tool performs introspection and displays the complete GraphQL schema including:
- Query, Mutation, and Subscription types
- All available types and their fields
- Schema directives and locations

---

## 📋 Use Cases

- **Security Testing**: Identify if introspection is enabled on production APIs
- **API Discovery**: Understand the structure of GraphQL APIs during assessments
- **Documentation**: Auto-generate schema documentation from live endpoints
- **Compliance**: Check GraphQL APIs against OWASP security guidelines  
