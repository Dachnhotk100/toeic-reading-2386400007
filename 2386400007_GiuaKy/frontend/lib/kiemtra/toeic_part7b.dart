import 'exam_screen.dart';

/// TOEIC Reading - Part 7 (câu 164-180) từ đề "Reading v04".
/// correct: 0 = A, 1 = B, 2 = C, 3 = D. Đáp án do người soạn xác định, cần rà soát lại.

const _p164 = '''Questions 164-167 refer to the following e-mail.

To: Theresa Pearle <tpearle@praguequarterly.cz>
From: Marek Koubek <mkoubek@bistrokoubek.cz>
Re: Press release
Date: 15 March

Dear Ms. Pearle,

Per our phone call earlier today, please find the press release for my new restaurant, Bistro Koubek, below. Thank you again for offering to print it in your magazine. It was interesting to hear your views on the growing English-speaking community in Prague that your publication caters to. We hope the restaurant will appeal to Czech citizens as well as Americans and other foreigners residing in or visiting Prague.

Best regards,
Marek Koubek

FOR IMMEDIATE RELEASE: CZECH-AMERICAN BISTRO OPENING ITS DOORS

PRAGUE (15 March) - Bistro Koubek, located at V Celnici 437/4, 110 00 Prague 1, will celebrate its grand opening with a party on Friday, 21 May, beginning at 6:00 P.M.

According to owner and head chef Marek Koubek, the restaurant will feature Cajun-Czech fusion cooking, combining popular menu items from New Orleans, Louisiana, such as gumbo and jambalaya, with traditional Czech cuisine.

Complimentary samples and beverages will be available during the grand opening event, but full meals will not be served. Normal hours of operation are 5:00 P.M. until midnight, seven days a week, beginning on 22 May. The menu can be viewed at www.bistrokoubek.cz.

Chef Koubek lived in Prague until age sixteen, when he moved with his family to New Orleans, where his father opened a restaurant. There, he worked in the kitchen while studying at the Louisiana Academy of Culinary Arts. After graduating, he was hired as head chef at Crescent City Eatery, where he earned four major awards for his unique menus and flair for meal presentation. He is thrilled to return to his childhood home and share the culinary heritage of two cultures with the city's diners.''';

const _p168 = '''Questions 168-171 refer to the following online chat discussion.

Peter Harrer [9:30 A.M.] Hi, everyone. I'll make this brief as I know you're all busy reading the manuscripts for the editorial meeting on Friday.

Cora Grant [9:31 A.M.] Did we change the time for that?

Peter Harrer [9:32 A.M.] It's still at 2:00, right?

Meili Shu [9:32 A.M.] Yes. At first we talked about having it in the morning, but I have an appointment at 10:00.

Peter Harrer [9:33 A.M.] OK. I'm glad we got that sorted out. I'd like to share Kwang's idea. Kwang, do you want to explain it?

Kwang Chun [9:35 A.M.] Sure. What if we encourage our customers to sign up to receive a newsletter each month by e-mail? We would include information about our special promotions or book giveaway contests. We could even have some of our authors write occasional articles.

Cora Grant [9:36 A.M.] Yes, they could give insights into their work or maybe discuss a favorite book.

Meili Shu [9:37 A.M.] It's a great idea! This kind of thing is getting more popular in business these days. And people always like a chance to win free books.

Peter Harrer [9:38 A.M.] Well, keep in mind we are a small press with a small budget. Would one of you like to get this idea off the ground?

Kwang Chun [9:39 A.M.] I suppose I should, since I'm proposing it. Maybe Meili would help?

Meili Shu [9:40 A.M.] Of course.

Peter Harrer [9:41 A.M.] OK, thanks everyone. See you all on Friday.''';

const _p172 = '''Questions 172-175 refer to the following document.

Haswell Tire Company Maintenance Warranty

At Haswell Tire Company, we know you depend on your tires to take you where you want to go. That's why we offer a lifetime warranty on tire maintenance for every tire you purchase from us. It covers tire inspection, rotation, and repairs free of charge.

Inspection: Our service crew will check the pressure, inflate the tires if necessary, and let you know when the tread is getting low.

Rotation: It's important to rotate your vehicle's tires periodically. Our team can perform this service for you in less than half an hour.

Repair: If you have a flat tire, our team will make every effort to repair the damage. If the tire can't be repaired, we'll offer you 20 percent off the regular price when you purchase a new tire.

Bring in your vehicle during regular business hours and our friendly service staff will help you get back on the road quickly. No appointment is necessary. Just show the receipt from your tire purchase. This warranty covers service for the life of the tires under the original purchaser and is not transferrable to other vehicles or owners.

Your satisfaction is our top priority. Unlike our competitors, we do not just sell tires. During our three decades as a local family-owned business, we have developed lasting relationships with our customers by providing outstanding service. Thank you for your business.''';

const _p176 = '''Questions 176-180 refer to the following e-mail and article.

To: Michael Kaelo <mkaelo@hawthorneclinic.bw>
From: Sophie Thabado <sthabado@Gaboronestar.bw>
Date: 20 February
Subject: RE: Event
Attachment: Dinner and lunch menu options

Dear Mr. Kaelo,

Thank you for considering the Gaborone Star Hotel for your event. Regarding your inquiry, we have four ballrooms that accommodate large groups: Jupiter, Saturn, Neptune, and Venus. They seat 400, 300, 200, and 100 guests respectively.

I've attached some lunch and dinner menu options, but we are happy to work with you regarding specific requests. We can arrange a sit-down meal or buffet-style service. We also provide audiovisual equipment for business presentations or celebrations.

Please let me know if you need any additional information.

Sincerely,
Sophie Thabado, Director of Events

Gaborone Times
20 May
Local Happenings

On 15 May, family members, friends, and colleagues of Dr. Patrick Matambo gathered at the Gaborone Star Hotel to celebrate his retirement, which will take effect on 1 June. For twenty years, Dr. Matambo has been the director of the Hawthorne Clinic, located near Hawthorne City University. Among the nearly 180 well-wishers in attendance were also some former patients who attested to the honoree's kindness and professionalism.

Dr. Matambo has also been a familiar face at local charity events, and in particular, he has helped to raise money for many area schools. His immediate plans are to take a month-long vacation on a cruise ship with his wife, Alicia Matambo.

Although Dr. Matambo is retiring, he will remain involved with the clinic as a consultant. A new director has been approved by the Hawthorne Clinic's board of trustees and is expected to be announced later this week.''';

const List<Question> toeicPart7b = [
  Question(no: 164, passage: _p164, text: 'Why did Mr. Koubek e-mail Ms. Pearle?', options: ['To invite her to a party', 'To provide content for an article', 'To announce the launch of a new Web site', 'To request her assistance in editing some text'], correct: 1),
  Question(no: 165, passage: _p164, text: 'The phrase "appeal to" in paragraph 1, line 4, is closest in meaning to', options: ['attract', 'join together', 'benefit', 'call upon'], correct: 0),
  Question(no: 166, passage: _p164, text: 'What is indicated about the event on May 21?', options: ['It will begin at 5:00 P.M.', 'Only a few people have been invited.', 'All items will be served free of charge.', 'Patrons must have a ticket to enter.'], correct: 2),
  Question(no: 167, passage: _p164, text: 'What is NOT stated about Mr. Koubek?', options: ['He grew up in Prague.', 'He has traveled extensively in Europe.', 'He worked in his father\'s restaurant.', 'He has won several cooking prizes.'], correct: 1),
  Question(no: 168, passage: _p168, text: 'Who most likely are the participants in the online chat discussion?', options: ['Staff at a marketing firm', 'Reporters at a local newspaper', 'Presenters at a conference', 'Colleagues at a publishing company'], correct: 3),
  Question(no: 169, passage: _p168, text: 'At 9:33 A.M., what does Mr. Harrer mean when he writes, "we got that sorted out"?', options: ['The manuscripts have all been assigned.', 'A meeting time has been agreed upon.', 'An appointment has been canceled.', 'New work policies have been followed.'], correct: 1),
  Question(no: 170, passage: _p168, text: 'What project is Mr. Chun taking on?', options: ['Developing a newsletter', 'Revising a budget', 'Reviewing a book', 'Writing an advice column'], correct: 0),
  Question(no: 171, passage: _p168, text: 'What does Ms. Shu agree to do?', options: ['Assist a colleague', 'Change her schedule', 'Interview an author', 'Take a business trip'], correct: 0),
  Question(no: 172, passage: _p172, text: 'The word "perform" in paragraph 3, line 2, is closest in meaning to', options: ['entertain', 'operate', 'portray', 'complete'], correct: 3),
  Question(no: 173, passage: _p172, text: 'According to the document, when will Haswell Tire Company provide a discount?', options: ['When a customer buys a replacement tire', 'When service takes longer than half an hour', 'When the company holds a special sale day', 'When a customer purchases tires for more than one vehicle'], correct: 0),
  Question(no: 174, passage: _p172, text: 'What must a customer have in order to receive a service covered by the warranty?', options: ['Proof of tire purchase', 'Documentation of a previous inspection', 'A copy of the warranty', 'A scheduled appointment'], correct: 0),
  Question(no: 175, passage: _p172, text: 'What is suggested about Haswell Tire Company?', options: ['It offers lower prices than other tire stores.', 'It emphasizes good customer relations.', 'It manufactures the tires that it sells.', 'It is an international corporation.'], correct: 1),
  Question(no: 176, passage: _p176, text: 'Why did Ms. Thabado send the e-mail?', options: ['To promote a new hotel', 'To offer special hotel discounts', 'To confirm her attendance at an event', 'To respond to a request for information'], correct: 3),
  Question(no: 177, passage: _p176, text: 'What was sent with the e-mail?', options: ['Photographs of event ballrooms', 'Information about meal choices', 'A list of hotel services', 'A form for ordering audio equipment'], correct: 1),
  Question(no: 178, passage: _p176, text: 'In what ballroom was the celebration most likely held?', options: ['Jupiter', 'Saturn', 'Neptune', 'Venus'], correct: 2),
  Question(no: 179, passage: _p176, text: 'What is NOT mentioned about Dr. Matambo?', options: ['He is planning leisure travel.', 'He moved to Hawthorne City twenty years ago.', 'He was in charge of a medical facility.', 'He has helped many local schools.'], correct: 1),
  Question(no: 180, passage: _p176, text: 'According to the article, what does Dr. Matambo plan to do?', options: ['Remain professionally active', 'Spend more time on hobbies', 'Teach some classes', 'Interview his replacement'], correct: 0),
];
