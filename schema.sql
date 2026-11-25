

BEGIN;


CREATE TABLE "User" (
    UserID       BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    FirstName    VARCHAR(100) NOT NULL,
    LastName     VARCHAR(100) NOT NULL,
    Email        VARCHAR(255) NOT NULL UNIQUE,
    PhoneNumber  VARCHAR(30),                      
    CreatedAt    TIMESTAMPTZ  NOT NULL DEFAULT now(),
    IsActive     BOOLEAN      NOT NULL DEFAULT TRUE,
    UserRole     VARCHAR(30)  NOT NULL,            
    Street       VARCHAR(150),
    City         VARCHAR(100),
    Province     VARCHAR(100)
);

CREATE TABLE Organization (
    OrgID           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    OrgName         VARCHAR(200) NOT NULL,
    OrgPrimaryEmail VARCHAR(255) NOT NULL UNIQUE,
    CreatedAt       TIMESTAMPTZ  NOT NULL DEFAULT now(),
    Street          VARCHAR(150),
    City            VARCHAR(100),
    Province        VARCHAR(100)
);

CREATE TABLE Conversation (
    ConversationID   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ConversationType VARCHAR(30) NOT NULL,         
    CreatedAt        TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE Allergen (
    AllergenID  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    Name        VARCHAR(100) NOT NULL UNIQUE,
    Description TEXT
);

CREATE TABLE FoodCategory (
    CategoryID   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    CategoryName VARCHAR(100) NOT NULL UNIQUE,
    Description  TEXT
);

CREATE TABLE DonationStatus (
    StatusID    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    Name        VARCHAR(50) NOT NULL UNIQUE,
    Description TEXT
);


CREATE TABLE Location (
    LocationID BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    Street     VARCHAR(150) NOT NULL,
    City       VARCHAR(100) NOT NULL,
    Province   VARCHAR(100) NOT NULL,
    UpdatedAt  TIMESTAMPTZ  NOT NULL DEFAULT now(),
    UserID     BIGINT REFERENCES "User"(UserID),
    OrgID      BIGINT REFERENCES Organization(OrgID)
);

CREATE TABLE User_Organization (
    UserID     BIGINT NOT NULL REFERENCES "User"(UserID)      ON DELETE CASCADE,
    OrgID      BIGINT NOT NULL REFERENCES Organization(OrgID) ON DELETE CASCADE,
    MemberRole VARCHAR(50) NOT NULL,
    PRIMARY KEY (UserID, OrgID)
);

CREATE TABLE OrganizationContactEmail (
    OrgID        BIGINT       NOT NULL REFERENCES Organization(OrgID) ON DELETE CASCADE,
    ContactEmail VARCHAR(255) NOT NULL,
    PRIMARY KEY (OrgID, ContactEmail)
);

CREATE TABLE OrganizationContactPhoneNumber (
    OrgID              BIGINT      NOT NULL REFERENCES Organization(OrgID) ON DELETE CASCADE,
    ContactPhoneNumber VARCHAR(30) NOT NULL,
    PRIMARY KEY (OrgID, ContactPhoneNumber)
);

CREATE TABLE Posts (
    PostID    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    Title     VARCHAR(200) NOT NULL,
    Content   TEXT         NOT NULL,
    CreatedAt TIMESTAMPTZ  NOT NULL DEFAULT now(),
    UserID    BIGINT       NOT NULL REFERENCES "User"(UserID)
);


CREATE TABLE Tags (
    TagID    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    TagLabel VARCHAR(50) NOT NULL,
    PostID   BIGINT      NOT NULL REFERENCES Posts(PostID) ON DELETE CASCADE
);


CREATE TABLE Message (
    MessageID      BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    SentAt         TIMESTAMPTZ NOT NULL DEFAULT now(),
    ReadAt         TIMESTAMPTZ,
    ConversationID BIGINT      NOT NULL REFERENCES Conversation(ConversationID) ON DELETE CASCADE
);

CREATE TABLE User_Conversation (
    UserID         BIGINT NOT NULL REFERENCES "User"(UserID)                ON DELETE CASCADE,
    ConversationID BIGINT NOT NULL REFERENCES Conversation(ConversationID)  ON DELETE CASCADE,
    PRIMARY KEY (UserID, ConversationID)
);



CREATE TABLE UserPreferences (
    ProfileID              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    UserID                 BIGINT NOT NULL UNIQUE                   
                           REFERENCES "User"(UserID) ON DELETE CASCADE,
    FoodPreference         VARCHAR(100),                               
    RadiusSearch           INTEGER CHECK (RadiusSearch > 0),         
    NotificationPreference VARCHAR(50),                              
    AlertSetting           VARCHAR(50),                                
    UpdatedAt              TIMESTAMPTZ NOT NULL DEFAULT now(),
    LocationID             BIGINT REFERENCES Location(LocationID) ON DELETE SET NULL
);

CREATE TABLE UserPref_Allergen (
    ProfileID  BIGINT NOT NULL REFERENCES UserPreferences(ProfileID) ON DELETE CASCADE,
    AllergenID BIGINT NOT NULL REFERENCES Allergen(AllergenID),
    PRIMARY KEY (ProfileID, AllergenID)
);

CREATE TABLE UserPref_FoodCateg (
    ProfileID  BIGINT NOT NULL REFERENCES UserPreferences(ProfileID) ON DELETE CASCADE,
    CategoryID BIGINT NOT NULL REFERENCES FoodCategory(CategoryID),
    PRIMARY KEY (ProfileID, CategoryID)
);


CREATE TABLE FoodItem (
    FoodItemID    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    Condition     VARCHAR(50) NOT NULL,
    DistributedOn TIMESTAMPTZ,
    UserID        BIGINT NOT NULL REFERENCES "User"(UserID)
);

CREATE TABLE FoodItem_Allergen (
    FoodItemID BIGINT NOT NULL REFERENCES FoodItem(FoodItemID) ON DELETE CASCADE,
    AllergenID BIGINT NOT NULL REFERENCES Allergen(AllergenID),
    PRIMARY KEY (FoodItemID, AllergenID)
);

CREATE TABLE FoodItem_FoodCategory (
    FoodItemID BIGINT NOT NULL REFERENCES FoodItem(FoodItemID) ON DELETE CASCADE,
    CategoryID BIGINT NOT NULL REFERENCES FoodCategory(CategoryID),
    PRIMARY KEY (FoodItemID, CategoryID)
);



CREATE TABLE DistributionEvent (
    EventID    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    EventType  VARCHAR(50) NOT NULL,
    TimeStart  TIMESTAMPTZ NOT NULL,
    TimeEnd    TIMESTAMPTZ NOT NULL,
    LocationID BIGINT      NOT NULL REFERENCES Location(LocationID),
    CHECK (TimeEnd > TimeStart)
);

CREATE TABLE User_DistributionEvent (
    UserID    BIGINT NOT NULL REFERENCES "User"(UserID)                 ON DELETE CASCADE,
    EventID   BIGINT NOT NULL REFERENCES DistributionEvent(EventID)     ON DELETE CASCADE,
    Role      VARCHAR(50) NOT NULL,
    Status    VARCHAR(50) NOT NULL,
    UpdatedAt TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (UserID, EventID)
);

CREATE TABLE Donation (
    DonationID BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    UpdatedAt  TIMESTAMPTZ NOT NULL DEFAULT now(),
    FoodItemID BIGINT NOT NULL REFERENCES FoodItem(FoodItemID),
    EventID    BIGINT REFERENCES DistributionEvent(EventID),   
    StatusID   BIGINT NOT NULL REFERENCES DonationStatus(StatusID)
);



CREATE INDEX idx_location_user          ON Location (UserID);
CREATE INDEX idx_location_org           ON Location (OrgID);
CREATE INDEX idx_userorg_org            ON User_Organization (OrgID);
CREATE INDEX idx_posts_user             ON Posts (UserID);
CREATE INDEX idx_tags_post              ON Tags (PostID);
CREATE INDEX idx_message_conversation   ON Message (ConversationID);
CREATE INDEX idx_userconv_conversation  ON User_Conversation (ConversationID);
CREATE INDEX idx_userprefs_location     ON UserPreferences (LocationID);
CREATE INDEX idx_userprefallergen_alg   ON UserPref_Allergen (AllergenID);
CREATE INDEX idx_userprefcateg_cat      ON UserPref_FoodCateg (CategoryID);
CREATE INDEX idx_fooditem_user          ON FoodItem (UserID);
CREATE INDEX idx_fooditemallergen_alg   ON FoodItem_Allergen (AllergenID);
CREATE INDEX idx_fooditemcategory_cat   ON FoodItem_FoodCategory (CategoryID);
CREATE INDEX idx_event_location         ON DistributionEvent (LocationID);
CREATE INDEX idx_userevent_event        ON User_DistributionEvent (EventID);
CREATE INDEX idx_donation_fooditem      ON Donation (FoodItemID);
CREATE INDEX idx_donation_event         ON Donation (EventID);
CREATE INDEX idx_donation_status        ON Donation (StatusID);

COMMIT;
