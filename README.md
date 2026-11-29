# Lumena Home: Home Service Booking Web Application

> **Student project.** This is a university coursework project (CSC577 and CSC584) at Universiti Teknologi MARA (UiTM). It is not a real business. All data is fictional, and **payments are simulated**: no payment gateway is connected, and the card fields are not stored or sent anywhere.

A web application where customers book home services such as cleaning, workers manage their schedules and jobs, and administrators manage their company. Built by a group of [number] students from October 2025 to February 2026, following the waterfall method.

## Features

- Landing page with service search, plus sign-up and login for customers, workers and administrators
- Browse services and book by date and time
- Payment page with a payment method choice and a 6% tax (SST) calculation
- Payment history and receipt pages
- Customer activity pages (current and history) and service feedback and ratings
- Worker dashboard, schedule and performance pages
- Administrator and company setup pages, and messages and notifications

*Edit this list so that it matches your final system.*

## Architecture (MVC with Jakarta EE)

| Layer | Technology | Package or folder |
|---|---|---|
| Model | JavaBeans | `lumenaModel` |
| Data access | DAO classes with JDBC | `lumenaDAO` |
| Business logic | EJB | `lumenaEJB` |
| Controller | Servlets | `lumenaServlet` |
| View | JSP | `src/main/webapp` |
| Database connection | JDBC (MySQL) | `lumenaDB` |

## Tech stack

- Java 21, Jakarta EE (Servlets, JSP, EJB)
- MySQL 8.0
- Apache Tomcat 11
- Eclipse IDE for Enterprise Java Developers

## My contribution

- Designed the Lumena logo
- Built the **payment module** across the MVC layers: `payment` (JavaBean), `PaymentDAO`, `PaymentEJB`, `PaymentServlet` and `payment.jsp`. It saves each booking's payment, calculates the 6% tax and keeps the chosen payment method if the session times out, then restores it after the customer logs back in
- Built the **payment history and receipt** page (`historyReceipt.jsp`)
- Created the sample data for the payment and rating tables

The other modules were built by my teammates. [Add teammates' names only if they agree.]

## Database

The schema and fictional sample data are in `database/lumena.sql`. The file creates the `lumena` database, so just run it in MySQL Workbench (File → Open SQL Script, then Execute).

Sample logins (all fictional, password `Password@123`): `customer1@example.com`, `worker1@example.com` and `admin1@example.com`.

## Running the project

1. Install JDK 21, Apache Tomcat 11 and MySQL 8.0.
2. Run `database/lumena.sql` in MySQL. It creates the `lumena` database and the sample data.
3. Open `src/main/java/lumenaDB/DBConnection.java` and `src/main/java/lumenaDAO/ServiceDAO.java`, and replace `YOUR_DB_USER` and `YOUR_DB_PASSWORD` with **your own** MySQL login. Real credentials are not included in this repository.
4. In Eclipse, choose File → Import → Existing Projects into Workspace and select this folder. Add Tomcat 11 as the server.
5. Right-click the project and choose Run As → Run on Server, then open `http://localhost:8080/LumenaHome/`.

## Screenshots

[Add 3-5 images: landing page, payment page, tax invoice, payment history. Use sample data only, with no real names, emails or card numbers.]

## Known limitations

- Payment is simulated and the card form is for demonstration only
- Password hashing uses unsalted SHA-256, and old plain-text passwords are still accepted. This is fine for coursework but not for a real system
- Database settings are written in the code and not read from a configuration file
- The project is a prototype and not fully tested

## Status

Completed as coursework in February 2026. Not under active development.
