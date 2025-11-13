--1. Create database
CREATE DATABASE EventWorkshopDB;
GO

USE EventWorkshopDB;
GO
--------------------------
--2. User Table
---------------------------

CREATE TABLE Users (
    UserID INT IDENTITY(1,1) PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE NOT NULL,
    PasswordHash VARCHAR(255) NOT NULL,
    Phone VARCHAR(20),
    Role VARCHAR(20) CHECK (Role IN ('Participant', 'Organizer')) DEFAULT 'Participant'
);

-- Sample users

INSERT INTO Users (FullName, Email, PasswordHash, Phone, Role)
VALUES
('Ali Raza', 'ali@example.com', 'hashed123', '03001234567', 'Participant'),
('Sara Khan', 'sara@example.com', 'hashed456', '03111234567', 'Organizer'),
('Ahmed Iqbal', 'ahmed@example.com', 'hashed789', '03211234567', 'Participant');

---------------------------------
--3.Categories Table
---------------------------------
CREATE TABLE Categories (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName VARCHAR(100) UNIQUE NOT NULL,
    Description VARCHAR(255)
);

--Sample Categories
INSERT INTO Categories (CategoryName, Description)
VALUES
('Technology', 'Tech-related events'),
('Business', 'Business and marketing workshops'),
('Education', 'Learning and training events'),
('Health', 'Health and wellness seminars');
-----------------------------------------
--Create table Venues
-----------------------------------------

CREATE TABLE Venues (
    VenueID INT IDENTITY(1,1) PRIMARY KEY,
    VenueName VARCHAR(150) NOT NULL,
    Address VARCHAR(255),
    City VARCHAR(100),
    Capacity INT NOT NULL
);
--Sample Venues

INSERT INTO Venues (VenueName, Address, City, Capacity)
VALUES
('Lahore Expo Center', 'Johar Town, Lahore', 'Lahore', 500),
('Karachi Conference Hall', 'Clifton Road, Karachi', 'Karachi', 200);


CREATE TABLE Events (
    EventID INT IDENTITY(1,1) PRIMARY KEY,
    EventName VARCHAR(200) NOT NULL,
    EventType VARCHAR(50) CHECK (EventType IN ('Workshop', 'Seminar', 'Conference', 'Other')),
    Description VARCHAR(MAX),
    StartDate DATETIME NOT NULL,
    EndDate DATETIME NOT NULL,
    Capacity INT NOT NULL,
    OrganizerID INT FOREIGN KEY REFERENCES Users(UserID),
    CategoryID INT FOREIGN KEY REFERENCES Categories(CategoryID),
    VenueID INT FOREIGN KEY REFERENCES Venues(VenueID)
);

-- Sample Events
INSERT INTO Events (EventName, EventType, Description, StartDate, EndDate, Capacity, OrganizerID, CategoryID, VenueID)
VALUES
('Tech Workshop on AI', 'Workshop', 'Hands-on AI learning session', '2025-09-10 10:00', '2025-09-10 16:00', 50, 2, 1, 1),
('Digital Marketing Seminar', 'Seminar', 'Learn modern marketing strategies', '2025-09-15 09:00', '2025-09-15 14:00', 100, 2, 2, 2);

--------------------------------------------------------
-- 6. Registrations Table
--------------------------------------------------------
CREATE TABLE Registrations (
    RegistrationID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT FOREIGN KEY REFERENCES Users(UserID),
    EventID INT FOREIGN KEY REFERENCES Events(EventID),
    RegistrationDate DATETIME DEFAULT GETDATE(),
    Status VARCHAR(20) CHECK (Status IN ('Pending', 'Confirmed', 'Cancelled')) DEFAULT 'Pending'
);

-- Sample Registrations
INSERT INTO Registrations (UserID, EventID, Status)
VALUES
(1, 1, 'Confirmed'),
(3, 1, 'Pending'),
(1, 2, 'Confirmed');

--------------------------------------------------------
-- 7. Payments Table
--------------------------------------------------------
CREATE TABLE Payments (
    PaymentID INT IDENTITY(1,1) PRIMARY KEY,
    RegistrationID INT FOREIGN KEY REFERENCES Registrations(RegistrationID),
    Amount DECIMAL(10,2) NOT NULL,
    PaymentDate DATETIME DEFAULT GETDATE(),
    PaymentMethod VARCHAR(20) CHECK (PaymentMethod IN ('CreditCard', 'BankTransfer', 'Cash')),
    Status VARCHAR(20) CHECK (Status IN ('Paid', 'Failed', 'Refunded')) DEFAULT 'Paid'
);

-- Sample Payments
INSERT INTO Payments (RegistrationID, Amount, PaymentMethod, Status)
VALUES
(1, 2000.00, 'CreditCard', 'Paid'),
(3, 1500.00, 'BankTransfer','Paid');
--------------------------------------------------------
-- 8. EventSpeakers Table
--------------------------------------------------------
CREATE TABLE EventSpeakers (
    SpeakerID INT IDENTITY(1,1) PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Expertise VARCHAR(200),
    Email VARCHAR(100) UNIQUE,
    Phone VARCHAR(20)
);

-- Sample Speakers
INSERT INTO EventSpeakers (FullName, Expertise, Email, Phone)
VALUES
('Dr. Ayesha Malik', 'Artificial Intelligence Expert', 'ayesha@ai.com', '03001230000'),
('Imran Sheikh', 'Digital Marketing Consultant', 'imran@marketing.com', '03111230000');

--------------------------------------------------------
-- 9. Event_Speaker_Map Table (Many-to-Many)
--------------------------------------------------------
CREATE TABLE Event_Speaker_Map (
    EventID INT FOREIGN KEY REFERENCES Events(EventID),
    SpeakerID INT FOREIGN KEY REFERENCES EventSpeakers(SpeakerID),
    PRIMARY KEY (EventID, SpeakerID)
);

-- Sample Speaker Assignments
INSERT INTO Event_Speaker_Map (EventID, SpeakerID)
VALUES
(1, 1),  -- Dr. Ayesha → AI Workshop
(2, 2);  -- Imran Sheikh → Marketing Seminar

--------------------------------------------------------
-- 10. Feedback Table
--------------------------------------------------------
CREATE TABLE Feedback (
    FeedbackID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT FOREIGN KEY REFERENCES Users(UserID),
    EventID INT FOREIGN KEY REFERENCES Events(EventID),
    Rating INT CHECK (Rating BETWEEN 1 AND 5),
    Comments VARCHAR(MAX),
    FeedbackDate DATETIME DEFAULT GETDATE()
);

-- Sample Feedback
INSERT INTO Feedback (UserID, EventID, Rating, Comments)
VALUES
(1, 1, 5, 'Excellent workshop, very informative!'),
(3, 1, 4, 'Good session but could be longer.');

--------------------------------------------------------
-- 11. Notifications Table
--------------------------------------------------------
CREATE TABLE Notifications (
    NotificationID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT FOREIGN KEY REFERENCES Users(UserID),
    Message VARCHAR(255),
    SentDate DATETIME DEFAULT GETDATE(),
    Status VARCHAR(20) CHECK (Status IN ('Sent', 'Pending')) DEFAULT 'Pending'
);

-- Sample Notifications
INSERT INTO Notifications (UserID, Message, Status)
VALUES
(1, 'Reminder: Your workshop starts tomorrow!', 'Sent'),
(3, 'Your registration is still pending for Tech Workshop on AI.', 'Pending');