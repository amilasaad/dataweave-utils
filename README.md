<div align="center">
  <img width="1200" height="475" alt="DataWeave Utilities Banner" src="/assets/images/dwx-logo.png" />
</div>

# DataWeave Utilities (`dataweave-utils`)

[![Maven Central](https://img.shields.io/maven-central/v/io.github.amilasaad/dataweave-utils.svg?label=Maven%20Central)](https://central.sonatype.com/artifact/io.github.amilasaad/dataweave-utils)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

A lightweight, reusable **DataWeave 2.x utility library** designed to simplify common transformation, validation, and data processing tasks in MuleSoft applications.

DataWeave Utilities provides a collection of reusable modules for working with strings, objects, arrays, validation, JSON, XML, dates, security, and enterprise integration patterns.

The goal is to help MuleSoft developers write cleaner, more consistent, and maintainable DataWeave code by reducing repetitive utility logic across projects.

---

# ✨ Features

## 🔧 General Utilities

- Reusable DataWeave helper functions
- Lightweight and dependency-free
- Designed for MuleSoft applications
- Modular imports
- Enterprise-focused utilities

## 🔒 Validation Utilities

- Email validation
- UUID validation
- String validation helpers
- Object field validation
- Data quality validation support

## 🔐 Security Utilities

- Sensitive data masking
- Payload sanitization
- Recursive field masking

## 📦 Data Processing Utilities

- Object manipulation
- Array processing
- String transformations
- JSON helpers
- Data normalization

---

# 📚 Included Functions Summary

DataWeave Utilities currently provides reusable modules for validation and sensitive data masking.

---

## Validation Utilities (`dw::Validation`)

| Function | Description |
|----------|-------------|
| `isEmail()` | Validates whether a string matches a valid email address format |
| `isUUID()` | Validates whether a string matches a valid UUID format following RFC 4122 |

---

## Masking Utilities (`dw::Mask`)

| Function | Description |
|----------|-------------|
| `maskFirst()` | Masks the first N characters while keeping the remaining characters visible |
| `maskLast()` | Masks the last N characters while keeping the leading characters visible |
| `maskMid()` | Masks the middle portion of a string while keeping characters visible at both ends |
| `maskCustom()` | Masks a custom character range using a starting index and length |
| `maskNestedPayload()` | Recursively masks sensitive values inside nested Objects and Arrays |

---

# 📦 Installation

Add the dependency to your Mule application's `pom.xml`.

```xml
<dependency>
    <groupId>io.github.amilasaad</groupId>
    <artifactId>dataweave-utils</artifactId>
    <version>0.0.1</version>
    <classifier>dw-library</classifier>
</dependency>