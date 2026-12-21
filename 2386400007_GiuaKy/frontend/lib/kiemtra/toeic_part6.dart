import 'exam_screen.dart';

/// TOEIC Reading - Part 6 (câu 131-146) từ đề "Reading v04".
/// Mỗi bài đọc có nhiều chỗ trống, chỗ trống được đánh số trong ngoặc.
/// correct: 0 = A, 1 = B, 2 = C, 3 = D. Đáp án do người soạn xác định, cần rà soát lại.

const _p131 = '''Questions 131-134 refer to the following e-mail.

From: Facilities Department
To: All Staff
Subject: AC issues
Date: 4 February

Please be advised that an equipment contractor, Torrono Sheet Metal, is scheduled to start work on the chiller enclosure at the rear of the building tomorrow morning. The contractor will be installing a steel cover to (131) ______ protect the inner workings of our heating and cooling equipment.

Expect to see technicians entering and leaving the building repeatedly, carting large machine parts and tools. There will be some noise associated with this project, and we ask for your patience.

(132) ______, you should probably look for on-street parking. The contractor's vans (133) ______ much of the driveway. (134) ______.

Jorge Carreras, Facilities Director''';

const _p135 = '''Questions 135-138 refer to the following e-mail.

To: Melina Ramos Sandoval
From: welcome@sourcework.ca
Date: 25 October
Subject: Registration complete

Dear Ms. Sandoval,

Welcome to the Source Work jobs network, the leading online career matching service. Your e-mail address, work experience, and preferences (135) ______ in our database. This information will be used to identify employers who are seeking job candidates just like (136) ______. In the future, you will receive periodic notifications about open positions in your area.

(137) ______. Therefore, we will not share your name or address with anyone. At any point, you can select the link at the bottom of any e-mail you receive from us to unsubscribe or change your e-mail preferences.

Thank you for (138) ______. If you have any questions or comments, feel free to contact us.

Sincerely,
The Source Work team''';

const _p139 = '''Questions 139-142 refer to the following memo.

From: Noora Simola, Vice President of Operations
To: All Employees
Date: February 8
Re: Payroll changes

Beginning on March 15, we will be using a new payroll service that will affect a number of our current payroll processes. First, weekly payroll checks will be mailed on Thursday instead of Friday. Direct-deposit payroll payments will also be processed a day (139) ______. Second, pay stubs for direct-deposit payments will no longer be e-mailed. Instead, employees will be able to (140) ______ this information by accessing their payroll accounts online.

Other processes will remain the same. All time cards will continue to be due to the payroll department by Monday at 6:00 P.M. (141) ______. A complete, updated list of instructions for payroll procedures (142) ______ to all employees on or before March 1. If you have any questions before then, please contact Leonti Belousov at ext. 5810.''';

const _p143 = '''Questions 143-146 refer to the following article.

Tasty Treat in Kentron

Kentron's own Groovato Gelato was founded in 2010 when Luciano Algieri, an Italian immigrant to the United States, bought a (143) ______ on Coverby Avenue. The building had previously housed the Hopscotch Ice Cream Company, and Algieri was able to hire many former Hopscotch employees. Teaching (144) ______ ice-cream crafters to make gelato proved to be an easy task.

(145) ______ his product, Algieri started with an old family recipe. He then enhanced the flavor with secret ingredients plus unusual combinations of fruits and nuts. (146) ______.

There are now three store locations in the Kentron area. Residents are lucky to have this gem!''';

const List<Question> toeicPart6 = [
  Question(no: 131, passage: _p131, text: 'Chọn đáp án cho chỗ trống (131).', options: ['better', 'quicker', 'sooner', 'harder'], correct: 0),
  Question(no: 132, passage: _p131, text: 'Chọn đáp án cho chỗ trống (132).', options: ['As a result', 'Also', 'Nevertheless', 'However'], correct: 0),
  Question(no: 133, passage: _p131, text: 'Chọn đáp án cho chỗ trống (133).', options: ['are blocking', 'will block', 'had blocked', 'block'], correct: 1),
  Question(no: 134, passage: _p131, text: 'Chọn câu phù hợp cho chỗ trống (134).', options: ['Send us your suggestions for a new facility.', 'I am writing to let you know about a maintenance issue.', 'Rather, they were not my first choice for this contract.', 'The work is expected to be completed by 2:00 P.M.'], correct: 3),
  Question(no: 135, passage: _p135, text: 'Chọn đáp án cho chỗ trống (135).', options: ['they record', 'are recording', 'that the record', 'have been recorded'], correct: 3),
  Question(no: 136, passage: _p135, text: 'Chọn đáp án cho chỗ trống (136).', options: ['us', 'me', 'you', 'ours'], correct: 2),
  Question(no: 137, passage: _p135, text: 'Chọn câu phù hợp cho chỗ trống (137).', options: ['Privacy is important to us.', 'Finding the perfect job can be difficult.', 'Our jobs database is updated weekly.', 'Your résumé has recently been reviewed.'], correct: 0),
  Question(no: 138, passage: _p135, text: 'Chọn đáp án cho chỗ trống (138).', options: ['investing', 'attending', 'competing', 'registering'], correct: 3),
  Question(no: 139, passage: _p139, text: 'Chọn đáp án cho chỗ trống (139).', options: ['twice', 'following', 'earlier', 'previously'], correct: 2),
  Question(no: 140, passage: _p139, text: 'Chọn đáp án cho chỗ trống (140).', options: ['view', 'correct', 'reject', 'enter'], correct: 0),
  Question(no: 141, passage: _p139, text: 'Chọn câu phù hợp cho chỗ trống (141).', options: ['Please note the change of day and time.', 'Most employees begin work at 8:00 A.M.', 'The payroll department is not operational.', 'Old time card forms will also still be valid.'], correct: 3),
  Question(no: 142, passage: _p139, text: 'Chọn đáp án cho chỗ trống (142).', options: ['will distribute', 'will be distributed', 'was distributed', 'distributing'], correct: 1),
  Question(no: 143, passage: _p143, text: 'Chọn đáp án cho chỗ trống (143).', options: ['dessert', 'vehicle', 'machine', 'factory'], correct: 3),
  Question(no: 144, passage: _p143, text: 'Chọn đáp án cho chỗ trống (144).', options: ['experiences', 'experience', 'experiencing', 'experienced'], correct: 3),
  Question(no: 145, passage: _p143, text: 'Chọn đáp án cho chỗ trống (145).', options: ['To create', 'Creates', 'Had created', 'Creation'], correct: 0),
  Question(no: 146, passage: _p143, text: 'Chọn câu phù hợp cho chỗ trống (146).', options: ['Banana walnut is slightly more expensive.', 'Some people still prefer Hopscotch ice cream.', 'The result is a rich and satisfying mixture of flavors.', 'Please try a sample and give us your feedback.'], correct: 2),
];
