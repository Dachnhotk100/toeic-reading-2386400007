import 'exam_screen.dart';

/// TOEIC Reading - Part 7 (câu 181-200) từ đề "Reading v04".
/// correct: 0 = A, 1 = B, 2 = C, 3 = D. Đáp án do người soạn xác định, cần rà soát lại.

const _p181 = '''Questions 181-185 refer to the following e-mail and schedule.

To: Vincent Reister <vreister@hexagonmail.com>
From: Florence Zhang <fzhang@zhtours.com.hk>
Re: Hong Kong Tour
Date: 3 May
Attachment: Tour Schedule

Dear Mr. Reister:

Thank you for your inquiry about tours with Zhang Hong Kong Tours, Inc. Thank you also for the compliment - I am very happy to hear that your business partner, Mr. Brown, was satisfied with our Creative HK tour last month and that he recommended our services to you.

We have a number of tours scheduled during your short visit to our city during the week of 24 May. I gather from your e-mail that you are most interested in viewing historical landmarks. We have a couple of options that I believe you would especially enjoy. As you can see from the attached schedule, one of those tours is already fully booked. I suggest that you book soon if you would like to secure a place on the other tour. I will be more than happy to reserve a seat for you as soon as you confirm. I look forward to your reply.

Sincerely,
Florence Zhang, Zhang Hong Kong Tours, Inc.

Zhang Hong Kong Tours, Inc. - May Tour Schedule
For more information about these and other tours, visit www.zhtours.com.hk

Date | Tour | Primary Stops | Hours/Duration | Price (US\$) | Availability
25 May | HK for Shoppers | Mall of Hong Kong; Hong Kong Markets | 9 A.M.-3 P.M. (6 hours) | \$45.00 | 4 spaces left
26 May | Creative HK | Film Archive; Gallery of Modern Art | 12 noon-5 P.M. (5 hours) | \$45.00 | 3 spaces left
27 May | HK History (Central District) | Lo Pan Temple; Bishop's House; Queen's Pier | 10 A.M.-2 P.M. (4 hours) | \$45.00 | Sold out
28 May | HK Outdoors | Kowloon Park; Cheung Sha Beach | 1 P.M.-6 P.M. (5 hours) | \$35.00 | 3 spaces left
30 May | HK History (Islands District) | Tin Hau Temple; Yeung Hau Temple; Yuk Hui Temple | 10 A.M.-2 P.M. (4 hours) | \$50.00 | 2 spaces left''';

const _p186 = '''Questions 186-190 refer to the following Web page and e-mails.

The Aeolus Jetbake 3 Convection Oven
This high-yield commercial oven uses circulated, heated air to cook food evenly and efficiently.
Features:
• Flexible user-installable options
• Spacious interior - 104 cm deep
• 5 racks and 11 different positions
• Removable wheels
• Bright internal LED lighting
• Selectable fan modes

From: Aldo Castro <aldoc@businessdining.com>
To: <customerservice@aeolusovens.com>
Subject: Temperature question
Date: May 1

To Whom It May Concern,

I'd like to share some feedback about the Aeolus Jetbake 3. Our company runs the dining service for the businesses located in the Red Umbrella Complex in downtown Austin. We purchased an Aeolus Jetbake 3 last month. This oven is by far the most efficient oven we've encountered, with its large capacity and rapid cooking times. This is critical, as my employees prepare meals for a large number of people each day. The lighting is great, so we can easily see what we're cooking, even with three or more racks in use at once. However, our croissants - a favorite, but tricky to make - are not turning out right and our pastry chef can't seem to find the right temperature settings. Also, why are the units on wheels? They are heavy, and we don't need to move ours around the kitchen, but the wheels take up space unnecessarily. I am not exactly sure what, if anything, we are doing incorrectly. Please let me know at your earliest convenience how we can bake more effectively.

Thank you for your prompt reply,
Aldo Castro

From: Iris Martz <imartz@aeolusovens.com>
To: Aldo Castro <aldoc@businessdining.com>
Subject: Your question
Date: May 5

Dear Mr. Castro,

Thank you for your recent e-mail about the Aeolus Jetbake 3. My guess is that the trouble you are having is related to the 1.0 control panel that is standard on most of our models. This is interchangeable with panel 2.0, which allows for finer adjustments and includes a feature to set the heat-circulating fan to three different modes. I will ship one to you without charge. Please reply with your shipping address and the serial number of your oven. It is located on the back, just under the factory inspection certificate.

Thank you for your purchase!

Yours sincerely,
Iris Martz
Customer Care''';

const _p191 = '''Questions 191-195 refer to the following e-mails and Web page.

To: jacknajarian@sellomail.com
From: guestservices@pamakanihotel.com
Subject: Surfing lessons
Date: May 10

Dear Mr. Najarian,

Thank you for writing to us at the Pamakani Hotel to ask if we could recommend a surfing school nearby. You will be happy to know that Lauloa Surf School (www.lauloasurfschool.com) is located on the beach just a few steps from our hotel. The prices are fair, and their lessons are quite good. Having taken a 4-hour lesson with the legendary Alana Kapaku myself, I can personally recommend them.

We look forward to greeting you and your daughter when you arrive on June 4. Please let us know if you have any further questions or needs before or during your stay. We are at your service.

Sincerely,
Regina Manibog
Representative, Guest Services, Pamakani Hotel

Lauloa Surf School - 2495 Kekau Road, Honolulu, HI 96815 - 808-555-0142

Group Lesson: For beginning and lower-intermediate surfers. Group lessons consist of 3 instructors and a maximum of 12 students. We'll form a group for you if you don't already have one.
• 2-hour lesson / \$75 per person
• Must be at least 13 years old.

Family and Friends Lesson: For beginning to upper-intermediate surfers. No more than 4 people. This lesson is for those who want one instructor just for themselves. You will surf more waves than in our regular Group Lesson.
• 2-hour lesson / \$100 per person
• Must be at least 13 years old.

Private Lesson: For all levels, beginning through advanced. You'll have our instructor all to yourself, and you'll learn whatever you want to learn about how to surf.
• 2-hour lesson / \$125 per person
• For safety reasons, children under 13 years old require a private lesson.

Professional Lesson: For advanced surfers. Learn advanced techniques from former professional surfer Alana Kapaku. Alana competed professionally for over 10 years. Her students have included famous movie stars!
• One-on-one 4-hour lesson / \$200 per person
• Must be at least 13 years old.

All surf lessons include: protective swim shirt, reef shoes, board leash, and surfboard rental.

To: information@lauloasurfschool.com
From: jacknajarian@sellomail.com
Subject: Surfing lessons
Date: June 17

Greetings,

I'm writing to thank you on behalf of my 12-year-old daughter for the wonderful surfing lesson she had during the week when she and I visited Hawaii. I've already told her that when we visit again, I'll purchase another lesson and even sign up with her this time, so we can both learn more about how to surf.

Thank you again. We can't wait to get back and enjoy the beach and waves together at Lauloa Surf School.

Sincerely,
Jack Najarian''';

const _p196 = '''Questions 196-200 refer to the following articles and program notes.

Pop Superstar Coming Home
LAFONT (May 23) - Sonia Benitez is coming back to where it all started, and she's giving back. The international pop superstar announced that she has added a free concert in Lafont to her Long Road tour, which begins on June 2. Benitez will perform in Lafont on July 17.

Born in nearby Ollender, Benitez moved to Lafont with her family when she was five years old. She graduated from Jasper High School, where she first caught the attention of peers and teachers by winning the school-wide talent show at the age of fourteen, the first time she ever set foot on a stage. Since then, she has embarked on a professional career that has taken her to five continents and has won her millions of fans all over the world.

Benitez made the decision to add a concert in Lafont when her manager, Jeremy Hampton, brought to her attention a three-day break after a show in Chicago. "It was obvious to both of us," Benitez said in a phone call from her recording studio in Los Angeles. "To be so close to Lafont with an extra three days and not do a show would be unthinkable. It was a very easy decision to make."

The only challenge was finding a venue that would accommodate all of Benitez' hometown fans. The town's largest theater seats only 1,200. Lafont Mayor Ellis Swanson came up with a creative solution. "He suggested an outdoor concert," said Benitez. "Not at a stadium, but at a local farm outside of town. That way there won't be a limit on how many people can attend. We'll just set up a stage in the middle of a huge field."

Local radio DJ Taylor Wendel estimates that as many as 8,000 fans might turn out for the concert. "Considering how popular Sonia is around here, and considering the concert is free, I think that's a conservative estimate," says Wendel. "It's going to be a memorable event."

Benitez Plays to Big Crowd
LAFONT (July 18) - Sonia Benitez' homecoming concert last night in a field at Gingham Hills Farm was nothing short of phenomenal. The crowd of 10,000-plus was delighted to welcome the hometown hero, who was making her first trip back to Lafont in more than 12 years. Benitez put on quite a show, extending her usual two-hour set of songs by another hour with an additional eight songs.

The evening's most memorable moment (of which there were many) came when Benitez was joined onstage by pianist Genevieve Parker, another native of Lafont and friend of Sonia's since the age of six. While perhaps not as well known as Benitez, Parker is an equally accomplished musician, having studied classical piano in Vienna and having toured internationally with the Vienna Touring Orchestra.

Sonia Benitez in Lafont - Special Notes
Gingham Hills Farm is proud to host Sonia Benitez' homecoming concert. Among the songs that Sonia will perform tonight are those listed below, which have special significance for Sonia and the Lafont community.
• "The Butterfly Song": Sonia's first composition, cowritten with her sister when she was eleven years old.
• "Dinner by the Riverbank": A song about the Walton River, which runs through Lafont, with backing vocals by the Jasper High School Choir.
• "A Single Morning": Sung by Sonia at her first-ever performance during high school.
• "Everybody Smiles": Sonia will be accompanied by a childhood friend on the piano.''';

const List<Question> toeicPart7c = [
  Question(no: 181, passage: _p181, text: 'What is the purpose of the e-mail?', options: ['To provide a referral', "To answer a question about a company's service", 'To update an itinerary for a new customer', 'To confirm a booking'], correct: 1),
  Question(no: 182, passage: _p181, text: 'How did Mr. Reister hear about Zhang Hong Kong Tours?', options: ['From a colleague', 'From a travel agent', 'From an advertisement', 'From an Internet search'], correct: 0),
  Question(no: 183, passage: _p181, text: 'What did Mr. Brown most likely see on his tour?', options: ['Markets', 'Temples', 'Paintings', 'Parks and beaches'], correct: 2),
  Question(no: 184, passage: _p181, text: 'What is suggested about Mr. Reister?', options: ['He is on a limited budget.', 'He will soon start a business.', 'He is interested in Chinese cuisine.', 'He will be in Hong Kong temporarily.'], correct: 3),
  Question(no: 185, passage: _p181, text: 'According to Ms. Zhang, what tour is most suitable for Mr. Reister?', options: ['HK Outdoors', 'HK for Shoppers', 'HK History (Islands District)', 'HK History (Central District)'], correct: 2),
  Question(no: 186, passage: _p186, text: 'In the first e-mail, the word "critical" in paragraph 1, line 4, is closest in meaning to', options: ['judgmental', 'important', 'dangerous', 'unexpected'], correct: 1),
  Question(no: 187, passage: _p186, text: "What feature of the oven listed on the Web page is NOT referred to in Mr. Castro's e-mail?", options: ['Ability to select fan modes', 'Spacious interior', 'Use of multiple racks', 'Bright internal LED lighting'], correct: 0),
  Question(no: 188, passage: _p186, text: "What does Mr. Castro's company do?", options: ['Prepare meals for business employees', 'Design food service equipment', 'Supply baked goods to local restaurants', 'Publish an online food magazine'], correct: 0),
  Question(no: 189, passage: _p186, text: 'Why does Ms. Martz write to Mr. Castro?', options: ["To provide information on how to remove the oven's wheels", 'To give him guidance in addressing an installation issue', 'To request his assistance with a cooking seminar', 'To offer a solution to a baking problem'], correct: 3),
  Question(no: 190, passage: _p186, text: 'What does Ms. Martz ask Mr. Castro to do?', options: ['Ship a part to her', 'Send her some product information', 'Consult an online resource', 'Write a follow-up review'], correct: 1),
  Question(no: 191, passage: _p191, text: 'Why did Ms. Manibog write the first e-mail?', options: ['To confirm a reservation', 'To reply to an inquiry', 'To obtain a recommendation', 'To introduce an instructor'], correct: 1),
  Question(no: 192, passage: _p191, text: 'In the first e-mail, the word "fair" in paragraph 1, line 4, is closest in meaning to', options: ['generous', 'objective', 'reasonable', 'light'], correct: 2),
  Question(no: 193, passage: _p191, text: 'What is most likely true about Ms. Manibog?', options: ['She is an advanced-level surfer.', 'She is the manager of Guest Services at Pamakani Hotel.', 'She previously worked for Lauloa Surf School.', "She is a close friend of Mr. Najarian's family."], correct: 0),
  Question(no: 194, passage: _p191, text: "How much did Mr. Najarian pay for his daughter's lesson?", options: ['\$75', '\$100', '\$125', '\$200'], correct: 2),
  Question(no: 195, passage: _p191, text: 'What is indicated about Mr. Najarian and his daughter?', options: ['They met Ms. Kapaku on the beach.', 'They travel on vacation to Hawaii every year.', 'They plan to stay at the Pamakani Hotel again.', 'They expect to take a surfing lesson together.'], correct: 3),
  Question(no: 196, passage: _p196, text: 'What is suggested about Lafont?', options: ['It has a new mayor.', "It is Ms. Benitez' birthplace.", 'It is located near Chicago.', 'It will be the first stop on a concert tour.'], correct: 0),
  Question(no: 197, passage: _p196, text: 'According to the first article, what problem with the concert had to be addressed?', options: ['Finding extra musicians', 'Locating a large enough space', 'Determining a possible date', 'Setting an affordable ticket price'], correct: 1),
  Question(no: 198, passage: _p196, text: 'What is indicated about the song "A Single Morning"?', options: ['It is about life in Lafont.', 'It is usually performed with a choir.', "It was Ms. Benitez' first song played on the radio.", 'It was sung by Ms. Benitez at a talent show.'], correct: 3),
  Question(no: 199, passage: _p196, text: "How did the concert in Lafont differ from Ms. Benitez' usual concerts?", options: ['It was an hour longer.', 'It was held in the daytime.', 'Attendees were seated in a stadium.', 'The Vienna Touring Orchestra opened the show.'], correct: 0),
  Question(no: 200, passage: _p196, text: 'What song did Ms. Parker perform in?', options: ['"The Butterfly Song"', '"Dinner by the Riverbank"', '"A Single Morning"', '"Everybody Smiles"'], correct: 3),
];
