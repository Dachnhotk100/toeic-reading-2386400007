import 'exam_screen.dart';

/// TOEIC Reading - Part 7 (câu 147-163) từ đề "Reading v04".
/// correct: 0 = A, 1 = B, 2 = C, 3 = D. Đáp án do người soạn xác định, cần rà soát lại.

const _p147 = '''Questions 147-148 refer to the following notice.

TASTE! SHARE! WIN!

Here at Sawadee World Bistro, our talented chefs bring the world to you by serving flavorful specialties from around the globe. Now with the click of a button, you can share your dining experience with the world!

Just take a picture of your meal and post it on our Web site. You will automatically be entered for a chance to win a \$100 gift card.

What are you waiting for?
www.sawadeeworldbistro.com/tastesharewin''';

const _p149 = '''Questions 149-150 refer to the following text-message chain.

Susan Rollins (10:12 A.M.)
I just looked through your preliminary design plans for the Miller house on Greenwood Lane. Everything looks great, especially the kitchen and main living area. My only concern is the practicality of the glass sunroom. Glass rooms often run over budget.

Myles Hart (10:15 A.M.)
The clients insisted I include the sunroom. They're going to try to find a way to finance it.

Susan Rollins (10:17 A.M.)
We'll need to make sure that's arranged before we finalize these plans. In the meantime, can you come up with a new design that leaves off this addition?

Myles Hart (10:18 A.M.)
Shouldn't be a problem. I'll work on it now. I'd planned to talk to the Millers later today, so I can discuss the budget with them then.''';

const _p151 = '''Questions 151-152 refer to the following instructions.

Verita Model JX41Ci - Instructions for Use
• Ensure that the electrical cord is untangled and then plug it into a nearby wall outlet.
• Choose the appropriate setting (floor, low carpet, high carpet) by using the dial on top of the machine.
• Turn the machine on by pushing the power button at the base of the handle. Run slowly and steadily over an area two or three times to pick up dirt and debris.
• If there is still debris in corners or other hard-to-reach areas, connect the appropriate attachment and use it on the specified area.''';

const _p153 = '''Questions 153-154 refer to the following text message.

From: Maria Bayardi 8:45 P.M. 555-0112
To: Steve Takiff
Hi, Steve. My flight was canceled, and the new one is tomorrow morning. Mr. Zhen's tour of our facility is also tomorrow morning. Can you show him around? He wants to see our warehousing procedures. He will arrive at 10:00 A.M., and then we've planned a lunch for him. The meeting information and the schedule are in a file folder on my desk. Call me if you have any questions. Thanks!''';

const _p155 = '''Questions 155-157 refer to the following e-mail.

To: Bo Xiao
From: David Morisseau
Date: May 16
Re: Order # 3A556

Dear Mr. Xiao,

Thank you very much for your recent purchase from Yippee.com! [1] . We are grateful for your business. We are proud to sell only high-quality products that we believe in and use ourselves. We also take pride in providing you with the best customer service possible. [2] .

To say thank you for your purchase, we would like to offer you 15% off your next order as well as free shipping. Visit our Web site at www.yippee.com to place your order. [3] . This offer expires 60 days from the date of this e-mail.

As part of our ongoing efforts to provide the best service available, Yippee.com routinely asks our customers for their feedback. Therefore, we invite you to visit www.yippee.com/survey to complete our customer-satisfaction survey. [4] .

Thank you again,
David Morisseau
Vice President of Customer Service
Yippee.com''';

const _p158 = '''Questions 158-160 refer to the following advertisement.

JON CHEUNG'S HOME REPAIR
No job is too small • Licensed and insured • Free estimates

➢ Laying and removal of carpet, tile, and wood flooring
➢ Installation of doors and replacement windows
➢ Construction and repair of decks and porches
➢ Installation of kitchen countertops and cabinets
➢ Minor plumbing and electrical work

For high-quality work at affordable prices, call 910-555-0148. If there is no answer, please leave a message, and someone will contact you by the following day. References available upon request.''';

const _p161 = '''Questions 161-163 refer to the following article.

Washington State to Introduce Its Very Own Apple
By Julia Richards for The Agri Monthly

Scientists at Scales University reported last month that they have completed the development of the "Shiner Crisp," the first apple that Washington state farmers will have trademarked all to themselves. [1] . The first Shiner Crisp is expected to become available to consumers as early as next year. [2] .

Apple breeders design new apples especially to better compete with such traditional apple varieties as Reds and Juiceys. The development process involves a considerable investment of time and money in repeated taste tests for their new fruits. [3] . Whereas Reds and Juiceys average \$1.29 per pound, new types of apples (such as the hugely popular Branburs and Honey-Sweets) are raking in at least three times as much.

These additions have major long-term impacts on the market, too. Two decades ago, Reds and Juiceys comprised over 50 percent of all apple sales; now their sales are less than 25 percent of the market. It is no wonder that apple breeders are racing to come up with the next popular apple! [4] .''';

const List<Question> toeicPart7a = [
  Question(no: 147, passage: _p147, text: 'Where would the notice most likely be posted?', options: ['On the wall of a restaurant', 'On the back page of a cookbook', 'On the cover of a photography magazine', 'On the door of a kitchen supply store'], correct: 0),
  Question(no: 148, passage: _p147, text: 'How can readers enter a contest?', options: ['By writing a review', 'By creating a recipe', 'By making a donation', 'By submitting a photograph'], correct: 3),
  Question(no: 149, passage: _p149, text: 'Where do the writers most likely work?', options: ['At a bank', 'At a glass factory', 'At an architectural firm', 'At a home-furnishings store'], correct: 2),
  Question(no: 150, passage: _p149, text: 'At 10:18 A.M., what does Mr. Hart mean when he writes, "Shouldn\'t be a problem"?', options: ['The project is well within the budget.', 'He is willing to draft an alternate plan.', 'He can meet with the Millers later today.', 'The Millers have agreed with a suggestion.'], correct: 1),
  Question(no: 151, passage: _p151, text: 'What is the purpose of the machine referred to in the instructions?', options: ['Preparing food', 'Heating', 'Packaging', 'Cleaning'], correct: 3),
  Question(no: 152, passage: _p151, text: 'What are users instructed to do each time before using the machine?', options: ["Connect all of the machine's attachments", "Adjust the machine's controls", 'Clean every part of the machine', 'Allow the machine to warm up'], correct: 1),
  Question(no: 153, passage: _p153, text: 'Why did Ms. Bayardi send the text to Mr. Takiff?', options: ['To find out when his flight arrives', 'To ask for directions to the warehouse', 'To give him an update', 'To cancel an appointment'], correct: 2),
  Question(no: 154, passage: _p153, text: 'What does Ms. Bayardi ask Mr. Takiff to do?', options: ['Plan a lunch', 'Give a tour', 'Reschedule an event', 'Call Mr. Zhen'], correct: 1),
  Question(no: 155, passage: _p155, text: 'What is the main purpose of the e-mail?', options: ['To offer a refund', 'To clarify some information', 'To express appreciation', 'To advertise a new product'], correct: 2),
  Question(no: 156, passage: _p155, text: 'What is Mr. Xiao asked to do?', options: ['Attend a celebratory event', "Evaluate a company's service", 'Send an e-mail within 60 days', 'Visit a new store that is opening soon'], correct: 1),
  Question(no: 157, passage: _p155, text: 'In which of the positions marked [1], [2], [3], and [4] does the following sentence best belong? "Please use code XB84RD when completing your order to receive the discount."', options: ['[1]', '[2]', '[3]', '[4]'], correct: 2),
  Question(no: 158, passage: _p158, text: 'What is indicated about Mr. Cheung?', options: ['He recently started a business.', 'His company is hiring.', 'His rates are reasonable.', 'He works part-time.'], correct: 2),
  Question(no: 159, passage: _p158, text: 'What is NOT mentioned as a task Mr. Cheung can do?', options: ['Fixing porches', 'Painting houses', 'Replacing floor coverings', 'Putting in new windows'], correct: 1),
  Question(no: 160, passage: _p158, text: 'According to the advertisement, what may a customer ask for?', options: ['Tile and carpet samples', 'Recommendations from other clients', 'Bigger work crews for rush jobs', 'Discounts for large-scale work'], correct: 1),
  Question(no: 161, passage: _p161, text: 'What is the purpose of the article?', options: ['To give an opinion on Shiner Crisp prices', 'To recruit students for Scales University', 'To provide a detailed explanation of price differences in the apple industry', 'To announce the design of a new apple'], correct: 3),
  Question(no: 162, passage: _p161, text: 'According to the article, what is true about Reds and Juiceys?', options: ['They are uniquely trademarked to Washington state.', 'They are less expensive than Honey-Sweets.', 'They have increased their sales recently.', 'They were bred by university scientists.'], correct: 1),
  Question(no: 163, passage: _p161, text: 'In which of the positions marked [1], [2], [3], and [4] does the following sentence best belong? "In other words, these new types of apples are designed for big flavor and big profits."', options: ['[1]', '[2]', '[3]', '[4]'], correct: 2),
];
