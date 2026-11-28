

-- create new user

INSERT INTO Users (
    AuthUID, FirstName, LastName, Email, UserRole
)
VALUES (
    'firebase-demo-005',
    'Adam',
    'Ahmed',
    'adam@example.com',
    'guest'
);

-- Create a post

INSERT INTO Posts (Title, Content, UserID)
VALUES (
    'Halal Chicken and rice',
    'Halal meals available for pickup today.',
    1
);

--Update a user's food preferences

UPDATE UserPreferences
SET FoodPreference = 'Halal',
    RadiusSearch = 10,
    UpdatedAt = NOW()
WHERE UserID = 1;


--Update a donation's status


UPDATE Donation
SET StatusID = (
    SELECT StatusID
    FROM DonationStatus
    WHERE Name = 'Completed'
),
UpdatedAt = NOW()
WHERE DonationID = '01';


-- Delete a user's post

DELETE FROM Posts
WHERE PostID = 1
AND UserID = 1;

-- Remove a notification

DELETE FROM Notification
WHERE NotificationID = 1
AND UserID = 1;

-- Display posts with halal food

SELECT DISTINCT p.*
FROM Posts p
JOIN Tags t ON p.PostID = t.PostID
WHERE LOWER(t.TagLabel) = 'halal'
ORDER BY p.CreatedAt DESC;

--Display the 10 most recent community posts

SELECT *
FROM Posts
ORDER BY CreatedAt DESC
LIMIT 10;

--Find organizations by name

SELECT OrgID, OrgName, OrgPrimaryEmail
FROM Organization
WHERE OrgName ILIKE '%food%'
OR OrgName ILIKE '%community%';

--Search for donations containing rice

SELECT *
FROM Donation
WHERE DonationTitle LIKE '%Rice%';


--Find donations between certain quantity

SELECT *
FROM Donation
WHERE ItemQuantities BETWEEN 5 AND 15;
--Find active donors 

SELECT *
FROM Users
WHERE UserRole = 'donor'
AND IsActive = TRUE;


--Display unique cities

SELECT DISTINCT City
FROM PostalCode
WHERE City IS NOT NULL
ORDER BY City ASC;

--Count total active users 

SELECT COUNT(*) AS TotalActiveUsers
FROM Users
WHERE IsActive = TRUE;

--Count food items by condition

SELECT Condition,
       COUNT(*) AS TotalFoodItems
FROM FoodItem
GROUP BY Condition
ORDER BY TotalFoodItems DESC;


--Calculate the total quantity of donated food

SELECT COALESCE(SUM(ItemQuantities), 0)
       AS TotalFoodQuantity
FROM Donation;

--Analyze donation quantities

SELECT
    ROUND(AVG(ItemQuantities), 2) AS AverageQuantity,
    MIN(ItemQuantities) AS SmallestDonation,
    MAX(ItemQuantities) AS LargestDonation
FROM Donation;

--Count users by role

SELECT UserRole,
       COUNT(*) AS TotalUsers
FROM Users
GROUP BY UserRole;

-- Find donations containing vegan food items

SELECT DISTINCT
    d.DonationID,
    d.DonationTitle,
    d.PickupTime,
    d.ItemQuantities
FROM Donation d
INNER JOIN FoodItem f
    ON d.DonationID = f.DonationID
INNER JOIN FoodItem_FoodCategory fc
    ON f.FoodItemID = fc.FoodItemID
INNER JOIN FoodCategory c
    ON fc.CategoryID = c.CategoryID
WHERE LOWER(c.CategoryName) = 'vegan';

--Display donations with pickup locations

SELECT
    d.DonationTitle,
    d.PickupTime,
    d.ItemQuantities,
    l.Street,
    p.City,
    p.Code AS PostalCode
FROM Donation d
INNER JOIN DistributionEvent e
    ON d.EventID = e.EventID
INNER JOIN Locations l
    ON e.LocationID = l.LocationID
INNER JOIN PostalCode p
    ON l.PostalCodeID = p.PostalCodeID;

-- Display all users and their preferences

SELECT
    u.UserID,
    u.FirstName,
    u.LastName,
    up.FoodPreference,
    up.RadiusSearch
FROM Users u
LEFT JOIN UserPreferences up
    ON u.UserID = up.UserID;

--Display all organizations and their members

SELECT
    o.OrgID,
    o.OrgName,
    u.FirstName,
    u.LastName,
    uo.MemberRole
FROM Organization o
LEFT JOIN User_Organization uo
    ON o.OrgID = uo.OrgID
LEFT JOIN Users u
    ON uo.UserID = u.UserID;

--Calculate available food quantities by city

SELECT
    p.City,
    COUNT(d.DonationID) AS TotalDonations,
    SUM(d.ItemQuantities) AS TotalFoodQuantity
FROM Donation d
INNER JOIN DonationStatus s
    ON d.StatusID = s.StatusID
INNER JOIN DistributionEvent e
    ON d.EventID = e.EventID
INNER JOIN Locations l
    ON e.LocationID = l.LocationID
INNER JOIN PostalCode p
    ON l.PostalCodeID = p.PostalCodeID
WHERE LOWER(s.Name) = 'available'
GROUP BY p.City
ORDER BY TotalFoodQuantity DESC;





--Stored procedure to mark a donation as completed

CREATE OR REPLACE PROCEDURE CompleteDonation(
    IN p_DonationID UUID
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_StatusID BIGINT;
BEGIN
    SELECT StatusID INTO v_StatusID
    FROM DonationStatus
    WHERE LOWER(Name) = 'completed';

    IF v_StatusID IS NULL THEN
        RAISE EXCEPTION 'Completed status not found';
    END IF;

    UPDATE Donation
    SET StatusID = v_StatusID,
        UpdatedAt = NOW()
    WHERE DonationID = p_DonationID;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Donation not found';
    END IF;
END;
$$;

CALL CompleteDonation(
    '000001'
);


-- Stored procedure to create a notification

CREATE OR REPLACE PROCEDURE CreateNotification(
    IN p_UserID BIGINT,
    IN p_Title VARCHAR,
    IN p_Content TEXT
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO Notification (
        UserID,
        Title,
        Content
    )
    VALUES (
        p_UserID,
        p_Title,
        p_Content
    );
END;
$$;


CALL CreateNotification(
    1,
    'New Food Available',
    'A new food donation is available near you.'
);





