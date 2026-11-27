CREATE EXTENSION IF NOT EXISTS pgcrypto;

BEGIN;

DROP TABLE IF EXISTS PostalCode CASCADE;
CREATE TABLE PostalCode (
    PostalCodeID BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    Code         VARCHAR(10) NOT NULL UNIQUE,    
    City         VARCHAR(100),
    Province     VARCHAR(100)
);

DROP TABLE IF EXISTS Conversations CASCADE;
CREATE TABLE Conversations (
    ConversationID   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ConversationType VARCHAR(30) NOT NULL,
    CreatedAt        TIMESTAMPTZ NOT NULL DEFAULT now()
);

DROP TABLE IF EXISTS Allergen CASCADE;
CREATE TABLE Allergen (
    AllergenID  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    Name        VARCHAR(100) NOT NULL UNIQUE,
    Description TEXT
);

DROP TABLE IF EXISTS FoodCategory CASCADE;
CREATE TABLE FoodCategory (
    CategoryID   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    CategoryName VARCHAR(100) NOT NULL UNIQUE,
    Description  TEXT
);

DROP TABLE IF EXISTS DonationStatus CASCADE;
CREATE TABLE DonationStatus (
    StatusID    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    Name        VARCHAR(50) NOT NULL UNIQUE,
    Description TEXT
);

DROP TABLE IF EXISTS Users CASCADE;
CREATE TABLE Users (
    UserID       BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    AuthUID      VARCHAR(128) NOT NULL UNIQUE,
    FirstName    VARCHAR(100),
    LastName     VARCHAR(100),
    Email        VARCHAR(255) UNIQUE,            
    PhoneNumber  VARCHAR(30),
    CreatedAt    TIMESTAMPTZ  NOT NULL DEFAULT now(),
    IsActive     BOOLEAN      NOT NULL DEFAULT TRUE,
    UserRole     VARCHAR(30)  NOT NULL DEFAULT 'guest',  
    Street       VARCHAR(150),
    PostalCodeID BIGINT REFERENCES PostalCode(PostalCodeID)
);

DROP TABLE IF EXISTS Organization CASCADE;
CREATE TABLE Organization (
    OrgID           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    OrgName         VARCHAR(200) NOT NULL,
    OrgPrimaryEmail VARCHAR(255) NOT NULL UNIQUE,
    CreatedAt       TIMESTAMPTZ  NOT NULL DEFAULT now(),
    Street          VARCHAR(150),
    PostalCodeID    BIGINT REFERENCES PostalCode(PostalCodeID)
);

DROP TABLE IF EXISTS Locations CASCADE;
CREATE TABLE Locations (
    LocationID   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    Street       VARCHAR(150) NOT NULL,
    PostalCodeID BIGINT       NOT NULL REFERENCES PostalCode(PostalCodeID),
    UpdatedAt    TIMESTAMPTZ  NOT NULL DEFAULT now(),
    UserID       BIGINT REFERENCES Users(UserID),
    OrgID        BIGINT REFERENCES Organization(OrgID)
);

DROP TABLE IF EXISTS User_Organization CASCADE;
CREATE TABLE User_Organization (
    UserID     BIGINT NOT NULL REFERENCES Users(UserID)         ON DELETE CASCADE,
    OrgID      BIGINT NOT NULL REFERENCES Organization(OrgID)   ON DELETE CASCADE,
    MemberRole VARCHAR(50) NOT NULL,
    PRIMARY KEY (UserID, OrgID)
);

DROP TABLE IF EXISTS OrganizationContactEmail CASCADE;
CREATE TABLE OrganizationContactEmail (
    OrgID        BIGINT       NOT NULL REFERENCES Organization(OrgID) ON DELETE CASCADE,
    ContactEmail VARCHAR(255) NOT NULL,
    PRIMARY KEY (OrgID, ContactEmail)
);

DROP TABLE IF EXISTS OrganizationContactPhoneNumber CASCADE;
CREATE TABLE OrganizationContactPhoneNumber (
    OrgID              BIGINT      NOT NULL REFERENCES Organization(OrgID) ON DELETE CASCADE,
    ContactPhoneNumber VARCHAR(30) NOT NULL,
    PRIMARY KEY (OrgID, ContactPhoneNumber)
);

DROP TABLE IF EXISTS Posts CASCADE;
CREATE TABLE Posts (
    PostID    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    Title     VARCHAR(200) NOT NULL,
    Content   TEXT         NOT NULL,
    CreatedAt TIMESTAMPTZ  NOT NULL DEFAULT now(),
    UserID    BIGINT       NOT NULL REFERENCES Users(UserID)
);

DROP TABLE IF EXISTS Tags CASCADE;
CREATE TABLE Tags (
    TagID    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    TagLabel VARCHAR(50) NOT NULL,
    PostID   BIGINT      NOT NULL REFERENCES Posts(PostID) ON DELETE CASCADE
);

DROP TABLE IF EXISTS Messages CASCADE;
CREATE TABLE Messages (
    MessageID      BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    SenderID       BIGINT      NOT NULL REFERENCES Users(UserID),
    Content        TEXT        NOT NULL,
    SentAt         TIMESTAMPTZ NOT NULL DEFAULT now(),
    ReadAt         TIMESTAMPTZ,
    ConversationID BIGINT      NOT NULL REFERENCES Conversations(ConversationID) ON DELETE CASCADE
);

DROP TABLE IF EXISTS User_Conversation CASCADE;
CREATE TABLE User_Conversation (
    UserID         BIGINT NOT NULL REFERENCES Users(UserID)                  ON DELETE CASCADE,
    ConversationID BIGINT NOT NULL REFERENCES Conversations(ConversationID)  ON DELETE CASCADE,
    PRIMARY KEY (UserID, ConversationID)
);

DROP TABLE IF EXISTS UserPreferences CASCADE;
CREATE TABLE UserPreferences (
    ProfileID              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    UserID                 BIGINT NOT NULL UNIQUE                      
                           REFERENCES Users(UserID) ON DELETE CASCADE,
    FoodPreference         VARCHAR(100),                               
    RadiusSearch           INTEGER CHECK (RadiusSearch > 0),           
    NotificationPreference VARCHAR(50),                                
    AlertSetting           VARCHAR(50),                                
    UpdatedAt              TIMESTAMPTZ NOT NULL DEFAULT now(),
    LocationID             BIGINT REFERENCES Locations(LocationID) ON DELETE SET NULL
);

DROP TABLE IF EXISTS UserPref_Allergen CASCADE;
CREATE TABLE UserPref_Allergen (
    ProfileID  BIGINT NOT NULL REFERENCES UserPreferences(ProfileID) ON DELETE CASCADE,
    AllergenID BIGINT NOT NULL REFERENCES Allergen(AllergenID) ON DELETE CASCADE,
    PRIMARY KEY (ProfileID, AllergenID)
);

DROP TABLE IF EXISTS UserPref_FoodCateg CASCADE;
CREATE TABLE UserPref_FoodCateg (
    ProfileID  BIGINT NOT NULL REFERENCES UserPreferences(ProfileID) ON DELETE CASCADE,
    CategoryID BIGINT NOT NULL REFERENCES FoodCategory(CategoryID) ON DELETE CASCADE,
    PRIMARY KEY (ProfileID, CategoryID)
);

DROP TABLE IF EXISTS DistributionEvent CASCADE;
CREATE TABLE DistributionEvent (
    EventID    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    EventType  VARCHAR(50) NOT NULL,
    TimeStart  TIMESTAMPTZ NOT NULL,
    TimeEnd    TIMESTAMPTZ NOT NULL,
    LocationID BIGINT      NOT NULL REFERENCES Locations(LocationID),
    CHECK (TimeEnd > TimeStart)
);

DROP TABLE IF EXISTS User_DistributionEvent CASCADE;
CREATE TABLE User_DistributionEvent (
    UserID    BIGINT NOT NULL REFERENCES Users(UserID)                 ON DELETE CASCADE,
    EventID   BIGINT NOT NULL REFERENCES DistributionEvent(EventID)    ON DELETE CASCADE,
    Role      VARCHAR(50) NOT NULL,
    Status    VARCHAR(50) NOT NULL,
    UpdatedAt TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (UserID, EventID)
);

DROP TABLE IF EXISTS Donation CASCADE;
CREATE TABLE Donation (
    DonationID     UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    DonationTitle  VARCHAR(100) NOT NULL,
    PickupTime     TIME         NOT NULL,     
    ItemQuantities BIGINT       NOT NULL,
    UpdatedAt      TIMESTAMPTZ  NOT NULL DEFAULT now(),
    EventID        BIGINT REFERENCES DistributionEvent(EventID),   
    StatusID       BIGINT NOT NULL REFERENCES DonationStatus(StatusID)
);

DROP TABLE IF EXISTS FoodItem CASCADE;
CREATE TABLE FoodItem (
    FoodItemID    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    Condition     VARCHAR(50) NOT NULL,
    DistributedOn TIMESTAMPTZ,
    UserID        BIGINT NOT NULL REFERENCES Users(UserID),                      
    DonationID    UUID   NOT NULL REFERENCES Donation(DonationID) ON DELETE CASCADE  
);

DROP TABLE IF EXISTS FoodItem_Allergen CASCADE;
CREATE TABLE FoodItem_Allergen (
    FoodItemID BIGINT NOT NULL REFERENCES FoodItem(FoodItemID) ON DELETE CASCADE,
    AllergenID BIGINT NOT NULL REFERENCES Allergen(AllergenID),
    PRIMARY KEY (FoodItemID, AllergenID)
);

DROP TABLE IF EXISTS FoodItem_FoodCategory CASCADE;
CREATE TABLE FoodItem_FoodCategory (
    FoodItemID BIGINT NOT NULL REFERENCES FoodItem(FoodItemID) ON DELETE CASCADE,
    CategoryID BIGINT NOT NULL REFERENCES FoodCategory(CategoryID),
    PRIMARY KEY (FoodItemID, CategoryID)
);

DROP TABLE IF EXISTS Notification CASCADE;
CREATE TABLE Notification (
    NotificationID BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    Title          VARCHAR(200) NOT NULL,
    Content        TEXT         NOT NULL,
    CreatedAt      TIMESTAMPTZ  NOT NULL DEFAULT now(),
    UserID         BIGINT NOT NULL REFERENCES Users(UserID) ON DELETE CASCADE,
    EventID        BIGINT REFERENCES DistributionEvent(EventID) ON DELETE SET NULL
);

DROP TABLE IF EXISTS UserActivity CASCADE;
CREATE TABLE UserActivity (
    ActivityID   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ActivityType VARCHAR(50) NOT NULL,
    OccurredAt   TIMESTAMPTZ NOT NULL DEFAULT now(),
    UserID       BIGINT NOT NULL REFERENCES Users(UserID),
    DonationID   UUID   REFERENCES Donation(DonationID) ON DELETE SET NULL,
    EventID      BIGINT REFERENCES DistributionEvent(EventID) ON DELETE SET NULL
);

DROP INDEX IF EXISTS idx_users_postalcode;
CREATE INDEX idx_users_postalcode       ON Users (PostalCodeID);

DROP INDEX IF EXISTS idx_org_postalcode;
CREATE INDEX idx_org_postalcode         ON Organization (PostalCodeID);

DROP INDEX IF EXISTS idx_location_user;
CREATE INDEX idx_location_user          ON Locations (UserID);

DROP INDEX IF EXISTS idx_location_org;
CREATE INDEX idx_location_org           ON Locations (OrgID);

DROP INDEX IF EXISTS idx_location_postalcode;
CREATE INDEX idx_location_postalcode    ON Locations (PostalCodeID);

DROP INDEX IF EXISTS idx_userorg_org;
CREATE INDEX idx_userorg_org            ON User_Organization (OrgID);

DROP INDEX IF EXISTS idx_posts_user;
CREATE INDEX idx_posts_user             ON Posts (UserID);

DROP INDEX IF EXISTS idx_tags_post;
CREATE INDEX idx_tags_post              ON Tags (PostID);

DROP INDEX IF EXISTS idx_message_conversation;
CREATE INDEX idx_message_conversation   ON Messages (ConversationID);

DROP INDEX IF EXISTS idx_message_sender;
CREATE INDEX idx_message_sender         ON Messages (SenderID);

DROP INDEX IF EXISTS idx_userconv_conversation;
CREATE INDEX idx_userconv_conversation  ON User_Conversation (ConversationID);

DROP INDEX IF EXISTS idx_userconv_location;
CREATE INDEX idx_userprefs_location     ON UserPreferences (LocationID);

DROP INDEX IF EXISTS idx_userprefallergen_alg;
CREATE INDEX idx_userprefallergen_alg   ON UserPref_Allergen (AllergenID);

DROP INDEX IF EXISTS idx_userprefcateg_cat;
CREATE INDEX idx_userprefcateg_cat      ON UserPref_FoodCateg (CategoryID);

DROP INDEX IF EXISTS idx_event_location;
CREATE INDEX idx_event_location         ON DistributionEvent (LocationID);

DROP INDEX IF EXISTS idx_userevent_event;
CREATE INDEX idx_userevent_event        ON User_DistributionEvent (EventID);

DROP INDEX IF EXISTS idx_donation_event;
CREATE INDEX idx_donation_event         ON Donation (EventID);

DROP INDEX IF EXISTS idx_donation_status;
CREATE INDEX idx_donation_status        ON Donation (StatusID);

DROP INDEX IF EXISTS idx_fooditem_user;
CREATE INDEX idx_fooditem_user          ON FoodItem (UserID);

DROP INDEX IF EXISTS idx_fooditem_donation;
CREATE INDEX idx_fooditem_donation      ON FoodItem (DonationID);

DROP INDEX IF EXISTS idx_fooditemallergen_alg;
CREATE INDEX idx_fooditemallergen_alg   ON FoodItem_Allergen (AllergenID);

DROP INDEX IF EXISTS idx_fooditemcategory_cat;
CREATE INDEX idx_fooditemcategory_cat   ON FoodItem_FoodCategory (CategoryID);

DROP INDEX IF EXISTS idx_notification_user;
CREATE INDEX idx_notification_user      ON Notification (UserID);

DROP INDEX IF EXISTS idx_notification_event;
CREATE INDEX idx_notification_event     ON Notification (EventID);

DROP INDEX IF EXISTS idx_activity_user;
CREATE INDEX idx_activity_user          ON UserActivity (UserID);

DROP INDEX IF EXISTS idx_activity_donation;
CREATE INDEX idx_activity_donation      ON UserActivity (DonationID);

DROP INDEX IF EXISTS idx_activity_event;
CREATE INDEX idx_activity_event         ON UserActivity (EventID);

COMMIT;
