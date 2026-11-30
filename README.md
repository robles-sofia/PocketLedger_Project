PocketLedger

PocketLedger is a personal finance web app designed to help students track their spending, manage monthly budgets, and organize transactions using AI. 

Features

- Create an account and log in with an email and password.
- Create checking, savings, credit, and cash accounts.
- Add, edit, delete, and import transactions from CSV files.
- Use default categories or create custom categories.
- Automatically categorize transactions using Google Gemini.
- Set monthly budgets and track spending by category.
- View net savings from previous months.
- View planned and actual spending on the dashboard.
- Choose a home currency and convert transaction amounts using historical exchange rates.

Tech Stack

Frontend: Next.js, React, TypeScript, Tailwind CSS, p5.js

Backend: Java 17, Spring Boot, Spring Security, Spring Data JPA, Hibernate

Database: MySQL hosted on Aiven

External API: Frankfurter for exchange rates

AI: Google Gemini for transaction categorization

Testing: JUnit, Mockito, Cucumber, H2

System Architecture

The frontend sends HTTP requests to the backend. The backend handles authentication, business logic, database operations, and external API calls. The frontend does not communicate directly with the database or external services.

The backend uses controllers to receive requests, services to handle business logic, and repositories to read and write data.

Project Structure

Frontend/pocketledger_project/ - Frontend application

Backend/pocketledger/ - Backend application

Database/ - Database initialization script

Docs/ - Project documentation and diagrams

api_contract.md - API endpoints and request/response details

Requirements

- Java 17 or newer
- Node.js and npm
- MySQL database
- Google Gemini API key
- Internet connection

How to Run

1. Database Setup

Run Database/initialize.sql on an empty MySQL database to create the tables and default categories.

Only run this script during the initial setup. Running it again will delete existing data.

2. Backend Setup

Create a .env file inside Backend/pocketledger/ with the following variables:

DB_HOST=your-database-host

DB_PORT=your-database-port

DB_NAME=your-database-name

DB_USER=your-database-user

DB_PASSWORD=your-database-password

JWT_SECRET=your-secret-key-at-least-32-characters

GEMINI_API_KEY=your-gemini-api-key

Run the following commands from the project root:

cd Backend/pocketledger

./mvnw spring-boot:run

The backend runs at http://localhost:8080.

To check if the backend is running, open http://localhost:8080/api/health. It should return OK.

3. Frontend Setup

Open a second terminal and run the following commands from the project root:

cd Frontend/pocketledger_project

npm install

npm run dev

Open http://localhost:3000 in a browser and register an account.

Testing

Automated backend tests use JUnit, Mockito, Cucumber, and an in-memory H2 database.

To run all backend tests:

cd Backend/pocketledger

./mvnw test

To run only the Cucumber tests:

./mvnw test -Dtest=RunCucumberTest

The Cucumber report can be found at target/cucumber-report.html.

The Gemini API test is skipped if the API key is not provided.

The frontend was tested manually by checking user actions, API connections, form validation, and error handling. TypeScript and ESLint were also used to check the frontend code.

API Documentation

All API endpoints are documented in api_contract.md, including request and response formats. Most endpoints require a valid JWT in the Authorization header.

Security

- Passwords are hashed using BCrypt.
- JWT is used for authentication and expires after 24 hours.
- Protected endpoints require a valid token.
- Users can only access their own financial data.
- Login is blocked after 100 failed attempts within one hour.
- Database credentials and API keys are stored in a .env file and are not committed to GitHub.

Known Limitations

- CSV import only supports one file format and does not check for duplicate transactions.
- AI categorization can be slow when processing many transactions.
- All accounts are treated as USD. Currency conversion is currently only available on the Transactions page.
- The Transactions page loads all transactions without pagination.
- There are no automated frontend tests yet.
- The application currently runs locally and has not been deployed.

Team Members

Sofia Robles

Rylee Sisson

Michal Smith

Nathan Livesay

Yu Zhang
