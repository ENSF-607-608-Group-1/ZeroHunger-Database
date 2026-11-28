SELECT * FROM postalcode;


INSERT INTO postalcode 
(postalcodeid, code, city, province)
OVERRIDING SYSTEM VALUE
VALUES
(1, 'T2P 1J9', 'Calgary', 'Alberta'),
(2, 'T2N 1N4', 'Calgary', 'Alberta'),
(3, 'T3K 2M7', 'Calgary', 'Alberta');

select * from postalcode;

INSERT INTO users (userid,authuid,firstname,lastname,email,phonenumber,isactive,userrole,street,postalcodeid) OVERRIDING SYSTEM VALUE VALUES
(1,'seed-auth-uid-001','Alex','Morgan','alex.morgan@example.test','555-0101',true,'donor','100 Sample Avenue',1),
(2,'seed-auth-uid-002','Jamie','Chen','jamie.chen@example.test','555-0102',true,'volunteer','200 Example Street',2),
(3,'seed-auth-uid-003','Taylor','Singh','taylor.singh@example.test','555-0103',true,'recipient','300 Demo Road',3),
(4,'seed-auth-uid-004','Riley','Patel','riley.patel@example.test','555-0104',true,'donor','400 Fiction Lane',1);

INSERT INTO conversations (conversationid,conversationtype,createdat) OVERRIDING SYSTEM VALUE VALUES
(1,'direct',now()-interval '3 days'),
(2,'group',now()-interval '2 days');

INSERT INTO allergen (allergenid,name,description) OVERRIDING SYSTEM VALUE VALUES
(1,'Peanuts','Peanut allergen'),
(2,'Tree nuts','Tree nut allergen'),
(3,'Milk','Milk and dairy allergen'),
(4,'Wheat','Wheat allergen'),
(5,'Soy','Soy allergen'),
(6,'Eggs','Egg allergen');

INSERT INTO foodcategory (categoryid,categoryname,description) OVERRIDING SYSTEM VALUE VALUES
(1,'Produce','Fresh fruits and vegetables'),
(2,'Bakery','Bread and baked goods'),
(3,'Dairy','Milk and dairy products'),
(4,'Pantry','Shelf-stable groceries'),
(5,'Prepared Meals','Ready-to-eat meals'),
(6,'Frozen','Frozen foods');

INSERT INTO donationstatus (statusid,name,description) OVERRIDING SYSTEM VALUE VALUES
(1,'Available','Listed and available for pickup'),
(2,'Reserved','Claimed and awaiting pickup'),
(3,'Distributed','Successfully distributed'),
(4,'Expired','No longer available');

INSERT INTO organization (orgid,orgname,orgprimaryemail,street,postalcodeid) OVERRIDING SYSTEM VALUE VALUES
(1,'Community Pantry Demo','contact@communitypantry.example.test','500 Demo Boulevard',2),
(2,'Neighbourhood Food Hub','hello@foodhub.example.test','600 Sample Crescent',3);

INSERT INTO locations (locationid,street,postalcodeid,userid,orgid) OVERRIDING SYSTEM VALUE VALUES
(1,'100 Sample Avenue',1,1,NULL),
(2,'200 Example Street',2,2,NULL),
(3,'300 Demo Road',3,3,NULL),
(4,'500 Demo Boulevard',2,NULL,1),
(5,'600 Sample Crescent',3,NULL,2),
(6,'400 Fiction Lane',1,4,NULL);

INSERT INTO user_organization (userid,orgid,memberrole) VALUES
(2,1,'volunteer'),
(3,1,'member'),
(4,2,'donor');

INSERT INTO organizationcontactemail (orgid,contactemail) VALUES
(1,'volunteer@communitypantry.example.test'),
(1,'events@communitypantry.example.test'),
(2,'contact@foodhub.example.test');

INSERT INTO organizationcontactphonenumber (orgid,contactphonenumber) VALUES
(1,'555-0201'),
(2,'555-0202');

INSERT INTO posts (postid,title,content,userid) OVERRIDING SYSTEM VALUE VALUES
(1,'Fresh produce available','We have extra seasonal produce available for community members.',1),
(2,'Volunteer signup','Volunteers are welcome at this weekend food distribution.',2),
(3,'Food donation tips','Please label packaged items and include expiry information when available.',4);

INSERT INTO tags (tagid,taglabel,postid) OVERRIDING SYSTEM VALUE VALUES
(1,'produce',1),
(2,'donation',1),
(3,'volunteers',2),
(4,'community',2),
(5,'food-safety',3);

INSERT INTO messages (messageid,senderid,content,sentat,conversationid) OVERRIDING SYSTEM VALUE VALUES
(1,1,'Hi! I can bring produce to the upcoming distribution.',now()-interval '2 days',1),
(2,2,'Thanks! Please let us know what time works.',now()-interval '1 day',1),
(3,2,'Welcome to the volunteer group. Details are posted here.',now()-interval '12 hours',2),
(4,3,'I can help organize the pickup table.',now()-interval '10 hours',2);

INSERT INTO user_conversation (userid,conversationid) VALUES
(1,1),(2,1),(2,2),(3,2),(4,2);

INSERT INTO userpreferences (profileid,userid,foodpreference,radiussearch,notificationpreference,alertsetting,locationid) OVERRIDING SYSTEM VALUE VALUES
(1,1,'Vegetarian',15,'Email','All donations',1),
(2,2,'No preference',10,'Push','Events',2),
(3,3,'Halal',20,'Email','Available food',3),
(4,4,'Vegan',12,'Push','Nearby donations',6);

INSERT INTO userpref_allergen (profileid,allergenid) VALUES
(3,1),(3,2),(3,3),(4,3);

INSERT INTO userpref_foodcateg (profileid,categoryid) VALUES
(1,1),(1,4),(2,5),(3,1),(3,4),(4,1),(4,2);

INSERT INTO distributionevent (eventid,eventtype,timestart,timeend,locationid) OVERRIDING SYSTEM VALUE VALUES
(1,'Community food pickup',now()+interval '2 days',now()+interval '2 days 3 hours',4),
(2,'Weekend food distribution',now()+interval '4 days',now()+interval '4 days 5 hours',5),
(3,'Volunteer sorting',now()+interval '1 day',now()+interval '1 day 2 hours',4);

INSERT INTO user_distributionevent (userid,eventid,role,status) VALUES
(2,1,'Volunteer','Confirmed'),
(3,1,'Participant','Confirmed'),
(4,2,'Donor','Confirmed'),
(2,3,'Organizer','Confirmed');

INSERT INTO donation (donationid,donationtitle,pickuptime,itemquantities,eventid,statusid) VALUES
('11111111-1111-4111-8111-111111111111','Fresh apples and pears','14:00',25,1,1),
('22222222-2222-4222-8222-222222222222','Whole grain bread loaves','15:30',12,1,2),
('33333333-3333-4333-8333-333333333333','Canned soup assortment','11:00',40,2,1),
('44444444-4444-4444-8444-444444444444','Frozen vegetable packs','12:00',18,2,1),
('55555555-5555-4555-8555-555555555555','Prepared vegetarian meals','17:00',10,3,3);

INSERT INTO fooditem (fooditemid,condition,distributedon,userid,donationid) OVERRIDING SYSTEM VALUE VALUES
(1,'Fresh',NULL,1,'11111111-1111-4111-8111-111111111111'),
(2,'Fresh',NULL,1,'11111111-1111-4111-8111-111111111111'),
(3,'Sealed',NULL,4,'22222222-2222-4222-8222-222222222222'),
(4,'Sealed',NULL,4,'33333333-3333-4333-8333-333333333333'),
(5,'Frozen',NULL,4,'44444444-4444-4444-8444-444444444444'),
(6,'Prepared',now()-interval '1 day',1,'55555555-5555-4555-8555-555555555555');

INSERT INTO fooditem_allergen (fooditemid,allergenid) VALUES
(3,4),(3,6),(4,5);

INSERT INTO fooditem_foodcategory (fooditemid,categoryid) VALUES
(1,1),(2,1),(3,2),(4,4),(5,6),(6,5);

INSERT INTO notification (notificationid,title,content,userid,eventid) OVERRIDING SYSTEM VALUE VALUES
(1,'Pickup reminder','Your pickup event is coming up soon.',1,1),
(2,'Volunteer confirmation','You are confirmed for the food sorting event.',2,3),
(3,'New donation','A new pantry donation is available.',3,2),
(4,'Event update','Please check the event details before arriving.',4,2);

INSERT INTO useractivity (activityid,activitytype,userid,donationid,eventid) OVERRIDING SYSTEM VALUE VALUES
(1,'DonationCreated',1,'11111111-1111-4111-8111-111111111111',1),
(2,'DonationReserved',3,'22222222-2222-4222-8222-222222222222',1),
(3,'EventJoined',2,NULL,3),
(4,'DonationDistributed',1,'55555555-5555-4555-8555-555555555555',3);


select * from users;

select code from postalcode where city = 'Calgary';