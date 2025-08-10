# mpay_task

A simple Java web application built with Spring Boot and Thymeleaf.

## Features

- Clean, modern UI with responsive design
- Form handling with Spring Boot controller
- Thymeleaf templating engine
- Gradient background and smooth animations
- Mobile-friendly responsive design

## Prerequisites

- Java 17 or higher
- Maven 3.6 or higher

## How to Run

1. **Navigate to the app directory:**
   ```bash
   cd app
   ```

2. **Build the project:**
   ```bash
   mvn clean install
   ```

3. **Run the application:**
   ```bash
   mvn spring-boot:run
   ```

4. **Open your browser and go to:**
   ```
   http://localhost:8080
   ```

## Project Structure

```
app/
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   └── com/example/
│   │   │       ├── SimpleWebAppApplication.java
│   │   │       └── controller/
│   │   │           └── HomeController.java
│   │   └── resources/
│   │       ├── templates/
│   │       │   └── index.html
│   │       └── application.properties
├── pom.xml
└── README.md
```

## What the App Does

- Displays a welcome message on the home page
- Provides a form where users can enter their name
- Shows a personalized greeting after form submission
- Features a beautiful, modern UI with gradient backgrounds

## Technologies Used

- **Spring Boot 3.2.0** - Main framework
- **Thymeleaf** - Template engine
- **Maven** - Build tool and dependency management
- **HTML5 & CSS3** - Frontend styling with modern features

## Customization

You can easily customize this app by:
- Modifying the `HomeController.java` to add new endpoints
- Updating the `index.html` template to change the UI
- Adding new dependencies in `pom.xml` for additional features
- Modifying `application.properties` for configuration changes 