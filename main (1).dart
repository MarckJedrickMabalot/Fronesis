import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const FronesisApp());

// ─── COLORS ───────────────────────────────────────────────────────────────────
const kPrimary   = Color(0xFF2A1A50);
const kAccent    = Color(0xFFD85A30);
const kBg        = Color(0xFFF0EEF8);
const kPurple    = Color(0xFFB0A0D8);
const kGreen     = Color(0xFF0F6E56);
const kBlue      = Color(0xFF185FA5);
const kBrown     = Color(0xFF854F0B);
const kPink      = Color(0xFF993556);
const kTeal      = Color(0xFF0D7377);
const kIndigo    = Color(0xFF3D3580);

// DATA MODELS
class Lesson {
  final String title;
  final String duration;
  final String description;
  final List<String> objectives;
  final List<LessonSection> sections;
  Lesson({required this.title, required this.duration, required this.description, required this.objectives, required this.sections});
}

class LessonSection {
  final String heading;
  final String content;
  LessonSection({required this.heading, required this.content});
}

class Subject {
  final String icon;
  final String name;
  final Color color;
  final List<Lesson> lessons;
  Subject({required this.icon, required this.name, required this.color, required this.lessons});
}

// ─── TRACK DATA ───────────────────────────────────────────────────────────────
final Map<String, List<Subject>> trackSubjects = {
  'ALS Track': [
    Subject(icon: '📐', name: 'Mathematics', color: kAccent, lessons: [
      Lesson(title: 'Whole Numbers & Operations', duration: '30 min', description: 'Master addition, subtraction, multiplication and division of whole numbers.',
        objectives: ['Perform basic arithmetic operations', 'Solve word problems', 'Apply PEMDAS/BODMAS'],
        sections: [
          LessonSection(heading: 'What are Whole Numbers?', content: 'Whole numbers are numbers without fractions or decimals. They include 0, 1, 2, 3, and so on. In daily life, we use whole numbers when counting objects, money, or people.\n\nExample: If you have 5 mangoes and buy 3 more, you have 5 + 3 = 8 mangoes.'),
          LessonSection(heading: 'Order of Operations (PEMDAS)', content: 'When solving math problems with multiple operations, follow this order:\n\n1. Parentheses first: (2 + 3)\n2. Exponents: 2³\n3. Multiplication & Division (left to right)\n4. Addition & Subtraction (left to right)\n\nExample: 2 + 3 × 4 = 2 + 12 = 14 (NOT 20)'),
          LessonSection(heading: 'Practice Problems', content: 'Try these problems:\n\n1. 15 + 27 - 8 = ?\n2. 6 × 4 ÷ 2 = ?\n3. (10 + 5) × 2 = ?\n\nAnswers: 34, 12, 30'),
        ]),
      Lesson(title: 'Fractions & Decimals', duration: '35 min', description: 'Understand fractions and decimals and how to convert between them.',
        objectives: ['Add and subtract fractions', 'Convert fractions to decimals', 'Solve real-world problems'],
        sections: [
          LessonSection(heading: 'Understanding Fractions', content: 'A fraction represents a part of a whole. It has two parts:\n• Numerator (top number) — how many parts you have\n• Denominator (bottom number) — total equal parts\n\nExample: If you eat 3 slices of an 8-slice pizza, you ate 3/8 of the pizza.'),
          LessonSection(heading: 'Adding Fractions', content: 'To add fractions with the same denominator, just add the numerators:\n1/4 + 2/4 = 3/4\n\nFor different denominators, find the LCD first:\n1/2 + 1/3 = 3/6 + 2/6 = 5/6'),
          LessonSection(heading: 'Fractions to Decimals', content: 'Divide the numerator by the denominator:\n1/2 = 1 ÷ 2 = 0.5\n1/4 = 1 ÷ 4 = 0.25\n3/4 = 3 ÷ 4 = 0.75\n\nThese are commonly used in prices and measurements.'),
        ]),
      Lesson(title: 'Algebra Basics', duration: '40 min', description: 'Introduction to variables, expressions and simple equations.',
        objectives: ['Understand variables', 'Simplify expressions', 'Solve one-step equations'],
        sections: [
          LessonSection(heading: 'What is Algebra?', content: 'Algebra uses letters (variables) to represent unknown numbers. It helps us solve problems where we do not know all the values yet.\n\nExample: If x + 5 = 12, what is x?\nx = 12 - 5 = 7'),
          LessonSection(heading: 'Solving Simple Equations', content: 'To solve an equation, isolate the variable on one side:\n\n2x = 10\nx = 10 ÷ 2\nx = 5\n\nAlways perform the same operation on both sides of the equation.'),
        ]),
    ]),
    Subject(icon: '🔬', name: 'Science', color: kBlue, lessons: [
      Lesson(title: 'The Scientific Method', duration: '25 min', description: 'Learn how scientists investigate questions and solve problems.',
        objectives: ['Identify steps of the scientific method', 'Formulate a hypothesis', 'Analyze results'],
        sections: [
          LessonSection(heading: 'Steps of the Scientific Method', content: 'Scientists follow these steps:\n\n1. Observation — Notice something interesting\n2. Question — Ask why or how it happens\n3. Hypothesis — Make an educated guess\n4. Experiment — Test your hypothesis\n5. Data Collection — Record results\n6. Conclusion — Was your hypothesis correct?\n\nExample: You notice plants near the window grow faster. Hypothesis: Plants need sunlight to grow.'),
          LessonSection(heading: 'Forming a Good Hypothesis', content: 'A good hypothesis:\n• Is testable\n• Makes a prediction\n• Is based on prior knowledge\n\nFormat: "If [cause], then [effect] because [reason]."\n\nExample: "If a plant gets more sunlight, then it will grow taller because sunlight provides energy for photosynthesis."'),
        ]),
      Lesson(title: 'Cells — The Building Blocks of Life', duration: '35 min', description: 'Explore the structure and function of plant and animal cells.',
        objectives: ['Identify cell parts', 'Compare plant vs animal cells', 'Understand cell functions'],
        sections: [
          LessonSection(heading: 'What is a Cell?', content: 'A cell is the smallest unit of life. All living things are made of cells. Some organisms are made of just one cell (bacteria) while humans have trillions of cells.\n\nThere are two main types:\n• Prokaryotic cells (no nucleus) — bacteria\n• Eukaryotic cells (has nucleus) — plants, animals, fungi'),
          LessonSection(heading: 'Key Cell Organelles', content: '• Nucleus — the "brain" of the cell, contains DNA\n• Mitochondria — the "powerhouse," produces energy (ATP)\n• Cell Membrane — controls what enters and exits\n• Ribosomes — make proteins\n• Vacuole — stores water and nutrients\n• Chloroplast — found in plant cells only, used for photosynthesis'),
          LessonSection(heading: 'Plant vs Animal Cells', content: 'Plant cells have:\n✓ Cell wall (rigid structure)\n✓ Chloroplasts (for photosynthesis)\n✓ Large central vacuole\n\nAnimal cells have:\n✓ No cell wall\n✓ No chloroplasts\n✓ Small or no vacuole\n✓ Centrioles (for cell division)'),
        ]),
      Lesson(title: 'Photosynthesis & Respiration', duration: '30 min', description: 'How plants make food and how all living things release energy.',
        objectives: ['Explain photosynthesis', 'Describe cellular respiration', 'Compare the two processes'],
        sections: [
          LessonSection(heading: 'Photosynthesis', content: 'Plants make their own food using sunlight, water, and carbon dioxide.\n\nFormula:\n6CO₂ + 6H₂O + light → C₆H₁₂O₆ + 6O₂\n\nIn simple terms:\nCarbon Dioxide + Water + Sunlight → Glucose + Oxygen\n\nThis is why plants are called producers — they produce food for themselves and other organisms.'),
          LessonSection(heading: 'Cellular Respiration', content: 'All living things break down glucose to release energy (ATP).\n\nFormula:\nC₆H₁₂O₆ + 6O₂ → 6CO₂ + 6H₂O + Energy (ATP)\n\nThis is the opposite of photosynthesis. It happens in the mitochondria and occurs 24/7 in all cells.'),
        ]),
    ]),
    Subject(icon: '📖', name: 'English', color: kGreen, lessons: [
      Lesson(title: 'Parts of Speech', duration: '30 min', description: 'Master the 8 parts of speech in English grammar.',
        objectives: ['Identify nouns, verbs, adjectives', 'Use pronouns correctly', 'Understand adverbs and prepositions'],
        sections: [
          LessonSection(heading: 'Nouns', content: 'A noun is a person, place, thing, or idea.\n\nTypes of nouns:\n• Common noun: dog, city, book\n• Proper noun: Manila, Jose Rizal, Nile River\n• Abstract noun: love, freedom, happiness\n• Collective noun: a flock of birds, a class of students\n\nExample sentence: "The student read a book in the library."'),
          LessonSection(heading: 'Verbs', content: 'A verb expresses action or state of being.\n\nAction verbs: run, eat, study, write\nLinking verbs: is, am, are, was, were, seem\nHelping verbs: can, will, should, have\n\nVerb tenses:\n• Past: She studied yesterday.\n• Present: She studies every day.\n• Future: She will study tomorrow.'),
          LessonSection(heading: 'Adjectives & Adverbs', content: 'Adjectives describe nouns:\n"The tall student won the quiz."\n(tall describes student)\n\nAdverbs describe verbs, adjectives, or other adverbs:\n"She runs quickly."\n"He is very smart."\n\nMany adverbs end in -ly: slowly, carefully, happily.'),
        ]),
      Lesson(title: 'Reading Comprehension', duration: '35 min', description: 'Strategies to understand and analyze written texts.',
        objectives: ['Identify main idea', 'Make inferences', 'Summarize a passage'],
        sections: [
          LessonSection(heading: 'Finding the Main Idea', content: 'The main idea is what a passage is mostly about. It is the central point the author wants to communicate.\n\nSteps to find the main idea:\n1. Read the entire passage\n2. Ask: "What is this mostly about?"\n3. Look at the first and last sentences of paragraphs\n4. Check if supporting details connect to it\n\nTip: The main idea is often stated in the topic sentence.'),
          LessonSection(heading: 'Making Inferences', content: 'An inference is a conclusion you make based on evidence and reasoning, even when the text does not directly state it.\n\nExample: "Maria rushed out of the house with an umbrella."\nInference: It was raining or about to rain.\n\nAsk yourself: "What does the author imply? What do I already know that helps explain this?"'),
        ]),
      Lesson(title: 'Essay Writing', duration: '45 min', description: 'How to plan, write and revise a well-structured essay.',
        objectives: ['Write a thesis statement', 'Organize body paragraphs', 'Write an effective conclusion'],
        sections: [
          LessonSection(heading: 'Essay Structure', content: 'A basic essay has 3 parts:\n\n1. Introduction\n   • Hook — grab the reader\'s attention\n   • Background information\n   • Thesis statement — your main argument\n\n2. Body Paragraphs (usually 3)\n   • Topic sentence\n   • Supporting evidence\n   • Analysis/explanation\n\n3. Conclusion\n   • Restate thesis\n   • Summarize key points\n   • Closing thought'),
          LessonSection(heading: 'Writing a Thesis Statement', content: 'A thesis statement tells the reader:\n• What your essay is about\n• Your position or argument\n• The main points you will discuss\n\nWeak: "Social media is popular."\nStrong: "Social media negatively affects students\' academic performance by causing distraction, sleep deprivation, and reduced face-to-face communication skills."'),
        ]),
    ]),
    Subject(icon: '🌍', name: 'Araling Panlipunan', color: kBrown, lessons: [
      Lesson(title: 'Kasaysayan ng Pilipinas', duration: '35 min', description: 'Pag-aralan ang mga pangunahing pangyayari sa kasaysayan ng Pilipinas.',
        objectives: ['Tukuyin ang mga panahon ng kasaysayan', 'Ipaliwanag ang kolonyalismo', 'Kilalanin ang mga bayani'],
        sections: [
          LessonSection(heading: 'Prehistorikong Pilipinas', content: 'Bago dumating ang mga Espanyol, may sariling kultura na ang mga Pilipino.\n\n• Ang mga unang Pilipino ay nanggaling sa Timog-Silangang Asya\n• Nagkaroon ng pakikipagkalakalan sa Tsina, Japan, at India\n• May sariling sistema ng pagsulat — ang Alibata (Baybayin)\n• Ang lipunan ay binubuo ng mga Barangay na pinamumunuan ng Datu'),
          LessonSection(heading: 'Panahon ng Kolonyalismo', content: 'Dumating ang mga Espanyol sa Pilipinas noong 1565 sa ilalim ni Miguel Lopez de Legazpi.\n\n333 taon ng pananakop ng Espanya (1565-1898):\n• Binago ang relihiyon — mula sa Islam/animismo patungong Kristiyanismo\n• Ipinakilala ang encomienda system\n• Nagkaroon ng mga himagsikan: Dagohoy, Diego Silang\n• Ang wikang Espanyol ay naging opisyal na wika'),
          LessonSection(heading: 'Mga Bayaning Pilipino', content: 'Dr. Jose Rizal (1861-1896)\n• Pambansang bayani ng Pilipinas\n• Sumulat ng Noli Me Tangere at El Filibusterismo\n• Binaril sa Bagumbayan (Luneta) noong Disyembre 30, 1896\n\nAndres Bonifacio (1863-1897)\n• Itinatag ang Katipunan noong 1892\n• Kilala bilang "Ama ng Rebolusyong Pilipino"'),
        ]),
      Lesson(title: 'Heograpiya ng Pilipinas', duration: '30 min', description: 'Alamin ang heograpiya, klima at natural na yaman ng Pilipinas.',
        objectives: ['Ilarawan ang lokasyon ng Pilipinas', 'Tukuyin ang mga rehiyon', 'Ipaliwanag ang klima'],
        sections: [
          LessonSection(heading: 'Lokasyon ng Pilipinas', content: 'Ang Pilipinas ay isang arkipelago sa Timog-Silangang Asya.\n\n• 7,641 na pulo ang bumubuo sa Pilipinas\n• Nasa pagitan ng Pacific Ocean at South China Sea\n• Ang pinakamalaking isla: Luzon, Visayas, Mindanao\n• Kabuuang lawak: 300,000 km²\n• Kabisera: Maynila (Metro Manila)'),
          LessonSection(heading: 'Klima ng Pilipinas', content: 'Ang Pilipinas ay may tropikal na klima.\n\n4 uri ng klima (PAGASA classification):\n• Type I: 2 tiyak na panahon (Tag-ulan at Tag-araw)\n• Type II: Walang tiyak na tag-araw, maaring umulan anumang oras\n• Type III: Walang tiyak na tag-ulan\n• Type IV: Umuulan buong taon\n\nAng Pilipinas ay tinatamaan ng average na 20 bagyo bawat taon.'),
        ]),
    ]),
  ],
  'STEM Track': [
    Subject(icon: '🧮', name: 'Advanced Math', color: kAccent, lessons: [
      Lesson(title: 'Quadratic Equations', duration: '45 min', description: 'Solve quadratic equations using factoring, completing the square, and the quadratic formula.',
        objectives: ['Factor quadratic expressions', 'Use the quadratic formula', 'Graph parabolas'],
        sections: [
          LessonSection(heading: 'What is a Quadratic Equation?', content: 'A quadratic equation has the form: ax² + bx + c = 0\nwhere a ≠ 0.\n\nExamples:\nx² - 5x + 6 = 0\n2x² + 3x - 2 = 0\n\nThe solutions are called roots. A quadratic equation can have:\n• 2 real roots\n• 1 repeated root\n• 2 complex roots'),
          LessonSection(heading: 'The Quadratic Formula', content: 'For ax² + bx + c = 0:\n\nx = (-b ± √(b² - 4ac)) / 2a\n\nExample: Solve x² - 5x + 6 = 0\na=1, b=-5, c=6\nx = (5 ± √(25-24)) / 2\nx = (5 ± 1) / 2\nx = 3 or x = 2'),
          LessonSection(heading: 'The Discriminant', content: 'The discriminant = b² - 4ac tells us the nature of roots:\n\n• If b²-4ac > 0 → 2 distinct real roots\n• If b²-4ac = 0 → 1 repeated real root\n• If b²-4ac < 0 → 2 complex (imaginary) roots'),
        ]),
      Lesson(title: 'Trigonometry', duration: '50 min', description: 'Introduction to trigonometric ratios, the unit circle, and solving triangles.',
        objectives: ['Define sin, cos, tan', 'Apply SOH-CAH-TOA', 'Solve right triangles'],
        sections: [
          LessonSection(heading: 'Trigonometric Ratios', content: 'For a right triangle with angle θ:\n\nSOH: sin θ = Opposite / Hypotenuse\nCAH: cos θ = Adjacent / Hypotenuse\nTOA: tan θ = Opposite / Adjacent\n\nMemory tip: "Some Old Horses Can Always Hear Their Owners Approach"'),
          LessonSection(heading: 'Special Angles', content: 'Memorize these values:\n\nAngle | sin  | cos  | tan\n30°  | 1/2  | √3/2 | 1/√3\n45°  | √2/2 | √2/2 | 1\n60°  | √3/2 | 1/2  | √3\n90°  | 1    | 0    | undefined'),
        ]),
    ]),
    Subject(icon: '⚗️', name: 'Chemistry', color: kTeal, lessons: [
      Lesson(title: 'Atomic Structure', duration: '40 min', description: 'Explore the structure of atoms, electron configuration and the periodic table.',
        objectives: ['Describe atomic structure', 'Write electron configurations', 'Understand periodic trends'],
        sections: [
          LessonSection(heading: 'Parts of an Atom', content: 'An atom consists of:\n\n• Nucleus (center):\n  - Protons (+) — determine the element\n  - Neutrons (neutral) — add mass\n\n• Electron Cloud:\n  - Electrons (-) — orbit the nucleus in shells\n  - Atomic number = number of protons\n  - Mass number = protons + neutrons'),
          LessonSection(heading: 'Electron Configuration', content: 'Electrons fill orbitals in order of increasing energy:\n1s, 2s, 2p, 3s, 3p, 4s, 3d...\n\nExample: Carbon (atomic number 6)\nConfiguration: 1s² 2s² 2p²\n\nValence electrons (outermost shell) determine chemical behavior.\nCarbon has 4 valence electrons → forms 4 bonds.'),
        ]),
      Lesson(title: 'Chemical Bonding', duration: '40 min', description: 'Understand ionic, covalent and metallic bonds.',
        objectives: ['Distinguish types of bonds', 'Draw Lewis structures', 'Predict molecular shapes'],
        sections: [
          LessonSection(heading: 'Types of Chemical Bonds', content: 'Ionic Bonds:\n• Between metals and nonmetals\n• Transfer of electrons\n• Example: NaCl (table salt)\n  Na⁺ + Cl⁻ → NaCl\n\nCovalent Bonds:\n• Between nonmetals\n• Sharing of electrons\n• Example: H₂O, CO₂, CH₄\n\nMetallic Bonds:\n• Between metal atoms\n• "Sea of electrons"\n• Explains conductivity of metals'),
        ]),
    ]),
    Subject(icon: '💻', name: 'Computer Science', color: kIndigo, lessons: [
      Lesson(title: 'Introduction to Programming', duration: '45 min', description: 'Learn the fundamentals of programming logic and algorithms.',
        objectives: ['Understand algorithms', 'Write pseudocode', 'Use flowcharts'],
        sections: [
          LessonSection(heading: 'What is Programming?', content: 'Programming is giving instructions to a computer to perform tasks. A program is a sequence of instructions written in a programming language.\n\nPopular languages:\n• Python — easy to learn, used in AI/data science\n• Java — used in Android apps\n• JavaScript — used in web development\n• Dart/Flutter — used in mobile apps (like this one!)'),
          LessonSection(heading: 'Algorithms', content: 'An algorithm is a step-by-step procedure to solve a problem.\n\nExample: Algorithm to make rice\n1. Measure 2 cups of rice\n2. Wash the rice 3 times\n3. Add 2.5 cups of water\n4. Cook for 20 minutes\n5. Let it rest for 5 minutes\n6. Serve\n\nGood algorithms are: Clear, Finite, Effective, and Produce the correct output.'),
          LessonSection(heading: 'Basic Python', content: 'Variables and output:\nname = "Juan"\nage = 16\nprint("Hello, " + name)\nprint("Age:", age)\n\nIf statement:\nif age >= 18:\n    print("Adult")\nelse:\n    print("Minor")\n\nLoop:\nfor i in range(5):\n    print(i)  # prints 0,1,2,3,4'),
        ]),
    ]),
    Subject(icon: '🧬', name: 'Biology', color: kGreen, lessons: [
      Lesson(title: 'Genetics & DNA', duration: '45 min', description: 'Understand heredity, DNA structure, and how traits are passed on.',
        objectives: ['Describe DNA structure', 'Explain Mendelian genetics', 'Solve genetics problems'],
        sections: [
          LessonSection(heading: 'DNA Structure', content: 'DNA (Deoxyribonucleic Acid) is the molecule that carries genetic information.\n\nStructure:\n• Double helix shape (like a twisted ladder)\n• Made of nucleotides\n• Each nucleotide has: sugar + phosphate + base\n• 4 bases: Adenine (A), Thymine (T), Guanine (G), Cytosine (C)\n• A pairs with T, G pairs with C\n\nDNA is found in the nucleus of every cell.'),
          LessonSection(heading: 'Mendelian Genetics', content: 'Gregor Mendel discovered laws of heredity using pea plants.\n\nKey terms:\n• Gene — unit of heredity\n• Allele — different forms of a gene (B = brown, b = blue)\n• Dominant — shown when present (B)\n• Recessive — only shown when two copies (bb)\n• Genotype — genetic makeup (BB, Bb, bb)\n• Phenotype — physical appearance\n\nPunnett Square for Bb × Bb:\n    B    b\nB  BB   Bb\nb  Bb   bb\nRatio: 3 brown : 1 blue'),
        ]),
    ]),
  ],
  'TESDA Track': [
    Subject(icon: '💻', name: 'ICT Fundamentals', color: kIndigo, lessons: [
      Lesson(title: 'Computer Hardware & Software', duration: '35 min', description: 'Identify computer components and understand operating systems.',
        objectives: ['Identify hardware components', 'Distinguish hardware from software', 'Navigate an OS'],
        sections: [
          LessonSection(heading: 'Computer Hardware', content: 'Hardware is the physical components of a computer:\n\nInput Devices:\n• Keyboard — enter text/commands\n• Mouse — point and click\n• Scanner — digitize documents\n• Microphone — record audio\n\nOutput Devices:\n• Monitor — display output\n• Printer — produce hard copies\n• Speakers — audio output\n\nStorage Devices:\n• HDD/SSD — permanent storage\n• USB Flash Drive — portable storage\n• RAM — temporary/working memory'),
          LessonSection(heading: 'Software Types', content: 'Software is a set of programs and instructions.\n\nSystem Software:\n• Operating System (Windows, macOS, Linux, Android)\n• Device drivers\n• Utilities\n\nApplication Software:\n• Office apps (Word, Excel, PowerPoint)\n• Web browsers (Chrome, Firefox)\n• Media players\n• Games\n\nThe OS manages hardware resources and provides a user interface.'),
        ]),
      Lesson(title: 'Microsoft Office Essentials', duration: '40 min', description: 'Learn Word, Excel and PowerPoint for professional use.',
        objectives: ['Create Word documents', 'Build Excel spreadsheets', 'Design PowerPoint presentations'],
        sections: [
          LessonSection(heading: 'Microsoft Word', content: 'Microsoft Word is used for creating documents.\n\nKey features:\n• Formatting: Bold (Ctrl+B), Italic (Ctrl+I), Underline (Ctrl+U)\n• Paragraph alignment: Left, Center, Right, Justify\n• Insert images, tables, headers, footers\n• Track Changes — for reviewing documents\n• Mail Merge — create personalized letters\n\nShortcuts:\nCtrl+S — Save\nCtrl+Z — Undo\nCtrl+P — Print\nCtrl+A — Select All'),
          LessonSection(heading: 'Microsoft Excel', content: 'Excel is used for data and calculations.\n\nKey concepts:\n• Cell address: A1, B2, C3 (column + row)\n• Formula starts with "="\n• =SUM(A1:A10) — adds A1 to A10\n• =AVERAGE(B1:B5) — average of values\n• =MAX(C1:C8) — largest value\n• =MIN(C1:C8) — smallest value\n• =IF(A1>50,"Pass","Fail") — conditional\n\nAlways start formulas with = sign!'),
        ]),
    ]),
    Subject(icon: '🍳', name: 'Food & Beverage Services', color: kAccent, lessons: [
      Lesson(title: 'Food Safety & Hygiene', duration: '30 min', description: 'Essential food safety practices in the kitchen and service areas.',
        objectives: ['Apply food safety standards', 'Practice personal hygiene', 'Prevent cross-contamination'],
        sections: [
          LessonSection(heading: 'Personal Hygiene', content: 'Food handlers must maintain strict personal hygiene:\n\n✓ Wash hands with soap for 20 seconds:\n  - Before handling food\n  - After using the toilet\n  - After touching raw meat\n  - After coughing or sneezing\n\n✓ Wear clean uniform and apron\n✓ Keep hair tied back or wear hair net\n✓ No jewelry near food preparation\n✓ Do not work when sick with vomiting or diarrhea'),
          LessonSection(heading: 'Temperature Control', content: 'The Temperature Danger Zone: 5°C to 60°C\nBacteria grow rapidly in this range.\n\nSafe temperatures:\n• Refrigerator: 0°C to 4°C\n• Freezer: -18°C or below\n• Hot food serving: 60°C or above\n• Cooking poultry: internal temp 74°C\n• Reheating: minimum 74°C\n\nNever leave cooked food at room temperature for more than 2 hours.'),
        ]),
      Lesson(title: 'Table Setting & Service', duration: '35 min', description: 'Learn proper table setting and professional food service techniques.',
        objectives: ['Set a formal table', 'Serve food professionally', 'Handle customer complaints'],
        sections: [
          LessonSection(heading: 'Basic Table Setting', content: 'Proper table setting order (left to right):\n\nLeft side:\n• Salad fork (outer)\n• Dinner fork (inner)\n\nCenter:\n• Dinner plate\n• Folded napkin\n\nRight side:\n• Dinner knife (blade facing plate)\n• Teaspoon\n• Soup spoon (outer)\n\nAbove plate:\n• Bread plate (upper left)\n• Water glass (upper right)\n• Wine glass (next to water glass)'),
          LessonSection(heading: 'Service Styles', content: 'Types of food service:\n\n1. American Service (Plate Service)\n   • Most common in restaurants\n   • Food plated in kitchen\n   • Served from the left, cleared from right\n\n2. Buffet Service\n   • Guests serve themselves\n   • Food displayed on buffet table\n\n3. Family Style\n   • Food placed on table\n   • Guests serve themselves\n\nRemember: "Serve from the left, pour from the right"'),
        ]),
    ]),
    Subject(icon: '🔧', name: 'Electrical Installation', color: kBrown, lessons: [
      Lesson(title: 'Electrical Safety', duration: '35 min', description: 'Essential safety practices when working with electrical systems.',
        objectives: ['Identify electrical hazards', 'Use PPE correctly', 'Apply lockout/tagout procedures'],
        sections: [
          LessonSection(heading: 'Electrical Hazards', content: 'Common electrical hazards:\n\n⚡ Electric Shock — current passing through the body\n🔥 Arc Flash — explosive release of energy\n🔥 Fire — from overloaded circuits or faulty wiring\n💥 Explosion — from flammable gases near sparks\n\nFactors affecting shock severity:\n• Amount of current (amperage)\n• Path through body\n• Duration of contact\n\nEven 10 milliamps can cause serious injury!'),
          LessonSection(heading: 'Personal Protective Equipment', content: 'Required PPE for electrical work:\n\n• Insulated gloves — rated for voltage level\n• Safety glasses — arc flash protection\n• Hard hat — with arc flash rating\n• Insulated tools — rated 1000V minimum\n• Safety shoes — rubber-soled\n• Arc flash suit — for high voltage work\n\nAlways inspect PPE before use. Never use damaged equipment.\n\nLockout/Tagout:\nAlways de-energize and lock out circuits before working on them.'),
        ]),
    ]),
    Subject(icon: '✂️', name: 'Dressmaking & Tailoring', color: kPink, lessons: [
      Lesson(title: 'Basic Sewing Techniques', duration: '40 min', description: 'Learn fundamental sewing skills and how to use a sewing machine.',
        objectives: ['Thread a sewing machine', 'Sew basic stitches', 'Read a pattern'],
        sections: [
          LessonSection(heading: 'Parts of a Sewing Machine', content: 'Key parts to know:\n\n• Needle — pierces the fabric\n• Presser Foot — holds fabric down\n• Feed Dogs — moves fabric forward\n• Bobbin — holds lower thread\n• Thread Tension Dial — controls stitch quality\n• Stitch Length Dial — controls stitch size\n• Hand Wheel — manual needle movement\n• Foot Pedal — controls speed\n\nAlways start slowly when learning — speed comes with practice!'),
          LessonSection(heading: 'Basic Stitches', content: 'Types of stitches:\n\n1. Straight Stitch — most common, joins fabrics\n2. Zigzag Stitch — prevents fraying on edges\n3. Back Stitch — strongest hand stitch\n4. Running Stitch — basic hand stitch\n5. Basting Stitch — temporary, long stitches\n\nSeam allowance:\n• Standard: 1.5 cm (5/8 inch)\n• Always include seam allowance when cutting fabric\n• Mark seam lines with chalk or fabric marker'),
        ]),
    ]),
  ],
};

// ─── API SERVICE ──────────────────────────────────────────────────────────────
class ApiService {
  static const String baseUrl = 'http://localhost:8000';
  static String? _token;

  static Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
  }

  static Future<void> saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  static Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  static bool get isLoggedIn => _token != null;

  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  static Future<Map<String, dynamic>> post(String path, Map body) async {
    try {
      final res = await http.post(Uri.parse('$baseUrl$path'), headers: headers, body: jsonEncode(body));
      final data = jsonDecode(res.body);
      if (res.statusCode >= 400) throw Exception(data['detail'] ?? 'Error');
      return data;
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  static Future<Map<String, dynamic>> get(String path) async {
    try {
      final res = await http.get(Uri.parse('$baseUrl$path'), headers: headers);
      final data = jsonDecode(res.body);
      if (res.statusCode >= 400) throw Exception(data['detail'] ?? 'Error');
      return data;
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }
}

// ─── APP ──────────────────────────────────────────────────────────────────────
class FronesisApp extends StatelessWidget {
  const FronesisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FRONESIS AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: kAccent), useMaterial3: true),
      home: const SplashScreen(),
    );
  }
}

// ─── SPLASH ───────────────────────────────────────────────────────────────────
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() { super.initState(); _check(); }

  Future<void> _check() async {
    await ApiService.loadToken();
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(
      builder: (_) => ApiService.isLoggedIn ? const MainShell() : const LoginScreen(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimary,
      body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(width: 90, height: 90,
            decoration: BoxDecoration(color: kAccent, borderRadius: BorderRadius.circular(22)),
            child: const Icon(Icons.auto_awesome, color: Colors.white, size: 46)),
        const SizedBox(height: 22),
        const Text('FRONESIS AI', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
        const SizedBox(height: 8),
        const Text('Adaptive Learning for Every Filipino', style: TextStyle(color: Colors.white60, fontSize: 13)),
        const SizedBox(height: 50),
        const CircularProgressIndicator(color: kAccent),
      ])),
    );
  }
}

// ─── LOGIN ────────────────────────────────────────────────────────────────────
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _e = TextEditingController();
  final _p = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _login() async {
    setState(() { _loading = true; _error = null; });
    try {
      final res = await ApiService.post('/auth/login', {'email': _e.text.trim(), 'password': _p.text});
      await ApiService.saveToken(res['token']);
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainShell()));
    } catch (e) {
      setState(() { _error = e.toString().replaceAll('Exception: ', ''); });
    } finally { setState(() { _loading = false; }); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimary,
      body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(28), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 40),
        Container(width: 60, height: 60, decoration: BoxDecoration(color: kAccent, borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.auto_awesome, color: Colors.white, size: 30)),
        const SizedBox(height: 26),
        const Text('Welcome back!', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
        const Text('Sign in to continue learning', style: TextStyle(color: Colors.white60, fontSize: 14)),
        const SizedBox(height: 36),
        _lbl('Email'), const SizedBox(height: 6), _fld(_e, 'your@email.com', false),
        const SizedBox(height: 16),
        _lbl('Password'), const SizedBox(height: 6), _fld(_p, '••••••••', true),
        const SizedBox(height: 24),
        if (_error != null) _errBox(_error!),
        SizedBox(width: double.infinity, child: ElevatedButton(
          onPressed: _loading ? null : _login,
          style: ElevatedButton.styleFrom(backgroundColor: kAccent, foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          child: _loading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : const Text('Sign In', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        )),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Text("Don't have an account? ", style: TextStyle(color: Colors.white60, fontSize: 13)),
          GestureDetector(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
              child: const Text('Sign Up', style: TextStyle(color: kAccent, fontSize: 13, fontWeight: FontWeight.w600))),
        ]),
      ]))),
    );
  }

  Widget _lbl(String t) => Text(t, style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500));
  Widget _fld(TextEditingController c, String h, bool o) => TextField(controller: c, obscureText: o, style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(hintText: h, hintStyle: const TextStyle(color: Colors.white38), filled: true, fillColor: Colors.white12,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kAccent, width: 1.5)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14)));
  Widget _errBox(String m) => Container(padding: const EdgeInsets.all(12), margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(color: kAccent.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
      child: Text(m, style: const TextStyle(color: Color(0xFFFF9A7A), fontSize: 13)));
}

// ─── REGISTER ─────────────────────────────────────────────────────────────────
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _n = TextEditingController();
  final _e = TextEditingController();
  final _p = TextEditingController();
  String _track = 'ALS Track';
  String _grade = 'Grade 10';
  bool _loading = false;
  String? _error;

  Future<void> _register() async {
    setState(() { _loading = true; _error = null; });
    try {
      final res = await ApiService.post('/auth/register', {'name': _n.text.trim(), 'email': _e.text.trim(), 'password': _p.text, 'grade': _grade, 'track': _track});
      await ApiService.saveToken(res['token']);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const MainShell()), (_) => false);
    } catch (e) {
      setState(() { _error = e.toString().replaceAll('Exception: ', ''); });
    } finally { setState(() { _loading = false; }); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimary,
      body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(28), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        GestureDetector(onTap: () => Navigator.pop(context), child: const Icon(Icons.arrow_back, color: Colors.white70)),
        const SizedBox(height: 24),
        const Text('Create Account', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
        const Text('Start your learning journey', style: TextStyle(color: Colors.white60, fontSize: 14)),
        const SizedBox(height: 30),
        _lbl('Full Name'), const SizedBox(height: 6), _fld(_n, 'Juan dela Cruz', false),
        const SizedBox(height: 14),
        _lbl('Email'), const SizedBox(height: 6), _fld(_e, 'your@email.com', false),
        const SizedBox(height: 14),
        _lbl('Password'), const SizedBox(height: 6), _fld(_p, '••••••••', true),
        const SizedBox(height: 14),
        _lbl('Grade Level'), const SizedBox(height: 6),
        _drop(_grade, ['Grade 7','Grade 8','Grade 9','Grade 10','Grade 11','Grade 12'], (v) => setState(() => _grade = v!)),
        const SizedBox(height: 14),
        _lbl('Learning Track'), const SizedBox(height: 6),
        _drop(_track, ['ALS Track','STEM Track','TESDA Track'], (v) => setState(() => _track = v!)),
        const SizedBox(height: 24),
        if (_error != null) _errBox(_error!),
        SizedBox(width: double.infinity, child: ElevatedButton(
          onPressed: _loading ? null : _register,
          style: ElevatedButton.styleFrom(backgroundColor: kAccent, foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          child: _loading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : const Text('Create Account', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        )),
      ]))),
    );
  }

  Widget _lbl(String t) => Text(t, style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500));
  Widget _fld(TextEditingController c, String h, bool o) => TextField(controller: c, obscureText: o, style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(hintText: h, hintStyle: const TextStyle(color: Colors.white38), filled: true, fillColor: Colors.white12,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kAccent, width: 1.5)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14)));
  Widget _drop(String val, List<String> items, Function(String?) fn) => DropdownButtonFormField<String>(
      value: val, onChanged: fn, dropdownColor: const Color(0xFF3A2060), style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(filled: true, fillColor: Colors.white12,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14)),
      items: items.map((i) => DropdownMenuItem(value: i, child: Text(i))).toList());
  Widget _errBox(String m) => Container(padding: const EdgeInsets.all(12), margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(color: kAccent.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
      child: Text(m, style: const TextStyle(color: Color(0xFFFF9A7A), fontSize: 13)));
}

// ─── MAIN SHELL ───────────────────────────────────────────────────────────────
class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _idx = 0;
  final _screens = const [HomeScreen(), ModuleScreen(), AITutorScreen(), ProfileScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_idx],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _idx, onTap: (i) => setState(() => _idx = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: kAccent, unselectedItemColor: const Color(0xFF9080B0), backgroundColor: Colors.white,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.grid_view_outlined), label: 'Modules'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: 'AI Tutor'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}

// ─── HOME SCREEN ──────────────────────────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, dynamic>? _progress;
  Map<String, dynamic>? _user;
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final p = await ApiService.get('/progress');
      final u = await ApiService.get('/auth/me');
      setState(() { _progress = p; _user = u; _loading = false; });
    } catch (_) { setState(() => _loading = false); }
  }

  String get _track => _user?['track'] ?? 'ALS Track';
  List<Subject> get _subjects => trackSubjects[_track] ?? trackSubjects['ALS Track']!;

  double _prog(String subject) {
    if (_progress == null) return 0;
    final list = _progress!['subjects'] as List? ?? [];
    final m = list.where((s) => s['subject'] == subject);
    if (m.isEmpty) return 0;
    return ((m.first['modules_done'] ?? 0) as int) / 8;
  }

  @override
  Widget build(BuildContext context) {
    final name  = _user?['name']  ?? 'Student';
    final grade = _user?['grade'] ?? 'Grade 10';
    final track = _user?['track'] ?? 'ALS Track';
    final totalDone = _progress?['total_modules_done'] ?? 0;
    final avgScore  = _progress?['overall_avg'] ?? 0;
    final streak    = _progress?['streak_days'] ?? 0;

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(child: _loading
          ? const Center(child: CircularProgressIndicator(color: kAccent))
          : RefreshIndicator(onRefresh: _load, child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                // ── Header ──
                Container(color: kPrimary, padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('FRONESIS AI', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                          Text('Good day, $name!', style: const TextStyle(color: Colors.white70, fontSize: 14)),
                          const SizedBox(height: 2),
                          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(color: kAccent.withOpacity(0.3), borderRadius: BorderRadius.circular(6)),
                              child: Text('$grade  ·  $track', style: const TextStyle(color: Colors.white70, fontSize: 11))),
                        ])),
                        CircleAvatar(radius: 24, backgroundColor: kAccent,
                            child: Text(name.isNotEmpty ? name[0].toUpperCase() : 'S',
                                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700))),
                      ]),
                      const SizedBox(height: 16),
                      // Stats Row
                      Row(children: [
                        _headerStat(Icons.book_outlined, '$totalDone', 'Modules Done'),
                        const SizedBox(width: 10),
                        _headerStat(Icons.star_outline, '$avgScore%', 'Avg Score'),
                        const SizedBox(width: 10),
                        _headerStat(Icons.local_fire_department_outlined, '$streak', 'Day Streak'),
                      ]),
                    ])),

                // ── Daily Quote ──
                Container(margin: const EdgeInsets.all(16), padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: kPurple.withOpacity(0.3))),
                    child: Row(children: [
                      Container(width: 36, height: 36, decoration: BoxDecoration(color: kPurple.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                          child: const Icon(Icons.format_quote, color: kPrimary, size: 20)),
                      const SizedBox(width: 12),
                      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('"Ang edukasyon ay hindi matatanggal sa iyo."', style: TextStyle(color: kPrimary, fontSize: 12, fontStyle: FontStyle.italic)),
                        SizedBox(height: 2),
                        Text('Daily Motivation', style: TextStyle(color: Color(0xFF9080B0), fontSize: 10)),
                      ])),
                    ])),

                // ── Quick Access ──
                _secLabel('Quick Access'),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(children: [
                      _quickBtn(Icons.chat_bubble_outline, 'AI Tutor', kAccent),
                      const SizedBox(width: 10),
                      _quickBtn(Icons.quiz_outlined, 'Take Quiz', kGreen),
                      const SizedBox(width: 10),
                      _quickBtn(Icons.mic_outlined, 'Voice AI', kBlue),
                      const SizedBox(width: 10),
                      _quickBtn(Icons.bar_chart, 'Progress', kPrimary),
                    ])),
                const SizedBox(height: 16),

                // ── Continue Learning ──
                _secLabel('Continue Learning'),
                SizedBox(height: 130, child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _subjects.length,
                  itemBuilder: (_, i) {
                    final s = _subjects[i];
                    final p = _prog(s.name);
                    return GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SubjectDetailScreen(subject: s))),
                      child: Container(width: 160, margin: const EdgeInsets.only(right: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(color: s.color, borderRadius: BorderRadius.circular(14)),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(s.icon, style: const TextStyle(fontSize: 24)),
                            const Spacer(),
                            Text(s.name, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 4),
                            Text('${(p * s.lessons.length).toInt()}/${s.lessons.length} lessons', style: const TextStyle(color: Colors.white70, fontSize: 10)),
                            const SizedBox(height: 6),
                            ClipRRect(borderRadius: BorderRadius.circular(2),
                                child: LinearProgressIndicator(value: p, backgroundColor: Colors.white30,
                                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white), minHeight: 4)),
                          ])),
                    );
                  },
                )),
                const SizedBox(height: 16),

                // ── Announcements ──
                _secLabel('Announcements'),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Column(children: [
                  _announcementCard('📢', 'New Modules Available', 'Check out the latest lessons added to your track!', kBlue),
                  const SizedBox(height: 8),
                  _announcementCard('🏆', 'Weekly Quiz Challenge', 'Complete all quizzes this week to earn a badge!', kGreen),
                  const SizedBox(height: 8),
                  _announcementCard('🎓', 'DepEd Partnership', 'FRONESIS modules are now aligned with the ALS curriculum.', kBrown),
                ])),
                const SizedBox(height: 20),

                // ── Progress Overview ──
                Container(margin: const EdgeInsets.symmetric(horizontal: 16), padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: kPurple.withOpacity(0.3), borderRadius: BorderRadius.circular(14)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('SUBJECT PROGRESS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: kPrimary, letterSpacing: 0.7)),
                      const SizedBox(height: 12),
                      ..._subjects.map((s) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Row(children: [Text(s.icon, style: const TextStyle(fontSize: 14)), const SizedBox(width: 6), Text(s.name, style: const TextStyle(fontSize: 12, color: kPrimary, fontWeight: FontWeight.w500))]),
                          Text('${(_prog(s.name) * 100).toInt()}%', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: s.color)),
                        ]),
                        const SizedBox(height: 4),
                        ClipRRect(borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(value: _prog(s.name), backgroundColor: Colors.white54,
                                valueColor: AlwaysStoppedAnimation<Color>(s.color), minHeight: 7)),
                      ]))),
                    ])),
                const SizedBox(height: 24),
              ]),
            ))),
    );
  }

  Widget _headerStat(IconData icon, String val, String lbl) => Expanded(child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(10)),
      child: Column(children: [
        Icon(icon, color: Colors.white70, size: 16),
        const SizedBox(height: 4),
        Text(val, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
        Text(lbl, style: const TextStyle(color: Colors.white54, fontSize: 9)),
      ])));

  Widget _quickBtn(IconData icon, String lbl, Color color) => Expanded(child: GestureDetector(
      onTap: () {},
      child: Container(padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
          child: Column(children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(height: 4),
            Text(lbl, style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w600)),
          ]))));

  Widget _secLabel(String t) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: Text(t.toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: kPrimary, letterSpacing: 0.7)));

  Widget _announcementCard(String emoji, String title, String body, Color color) => Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 36, height: 36, decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
            child: Center(child: Text(emoji, style: const TextStyle(fontSize: 18)))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kPrimary)),
          const SizedBox(height: 2),
          Text(body, style: const TextStyle(fontSize: 11, color: Color(0xFF6B5B8A))),
        ])),
      ]));
}

// ─── MODULE SCREEN ────────────────────────────────────────────────────────────
class ModuleScreen extends StatefulWidget {
  const ModuleScreen({super.key});
  @override
  State<ModuleScreen> createState() => _ModuleScreenState();
}

class _ModuleScreenState extends State<ModuleScreen> {
  String _track = 'ALS Track';

  @override
  Widget build(BuildContext context) {
    final subjects = trackSubjects[_track] ?? [];
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(child: Column(children: [
        Container(color: kPrimary, padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Learning Modules', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
              const Text('Choose your track and subject', style: TextStyle(color: Colors.white60, fontSize: 12)),
              const SizedBox(height: 14),
              Row(children: ['ALS Track','STEM Track','TESDA Track'].map((t) => Expanded(child: GestureDetector(
                onTap: () => setState(() => _track = t),
                child: Container(margin: const EdgeInsets.only(right: 8), padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: _track == t ? kAccent : Colors.white12,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(t.replaceAll(' Track', ''), textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: _track == t ? Colors.white : Colors.white60))),
              ))).toList()),
            ])),
        Expanded(child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: subjects.length,
          itemBuilder: (_, i) {
            final s = subjects[i];
            return GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SubjectDetailScreen(subject: s))),
              child: Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: s.color.withOpacity(0.3))),
                  child: Row(children: [
                    Container(width: 52, height: 52, decoration: BoxDecoration(color: s.color, borderRadius: BorderRadius.circular(12)),
                        child: Center(child: Text(s.icon, style: const TextStyle(fontSize: 26)))),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: kPrimary)),
                      const SizedBox(height: 4),
                      Text('${s.lessons.length} lessons available', style: const TextStyle(fontSize: 12, color: Color(0xFF6B5B8A))),
                      const SizedBox(height: 6),
                      Row(children: s.lessons.take(3).map((l) => Container(margin: const EdgeInsets.only(right: 6), padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: s.color.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                          child: Text(l.title.split(' ').take(2).join(' '), style: TextStyle(fontSize: 9, color: s.color, fontWeight: FontWeight.w600)))).toList()),
                    ])),
                    Icon(Icons.chevron_right, color: s.color, size: 22),
                  ])),
            );
          },
        )),
      ])),
    );
  }
}

// ─── SUBJECT DETAIL SCREEN ────────────────────────────────────────────────────
class SubjectDetailScreen extends StatelessWidget {
  final Subject subject;
  const SubjectDetailScreen({super.key, required this.subject});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(child: Column(children: [
        Container(color: subject.color, padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              GestureDetector(onTap: () => Navigator.pop(context), child: const Icon(Icons.arrow_back, color: Colors.white, size: 22)),
              const SizedBox(height: 12),
              Row(children: [
                Text(subject.icon, style: const TextStyle(fontSize: 36)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(subject.name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                  Text('${subject.lessons.length} lessons', style: const TextStyle(color: Colors.white70, fontSize: 13)),
                ])),
              ]),
            ])),
        Expanded(child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: subject.lessons.length,
          itemBuilder: (_, i) {
            final lesson = subject.lessons[i];
            return GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LessonScreen(lesson: lesson, subject: subject))),
              child: Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: subject.color.withOpacity(0.2))),
                  child: Row(children: [
                    Container(width: 44, height: 44, decoration: BoxDecoration(color: subject.color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
                        child: Center(child: Text('${i + 1}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: subject.color)))),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(lesson.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kPrimary)),
                      const SizedBox(height: 4),
                      Text(lesson.description, style: const TextStyle(fontSize: 11, color: Color(0xFF6B5B8A)), maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 6),
                      Row(children: [
                        Icon(Icons.access_time, size: 12, color: subject.color),
                        const SizedBox(width: 4),
                        Text(lesson.duration, style: TextStyle(fontSize: 11, color: subject.color, fontWeight: FontWeight.w600)),
                        const SizedBox(width: 12),
                        Icon(Icons.check_circle_outline, size: 12, color: subject.color),
                        const SizedBox(width: 4),
                        Text('${lesson.objectives.length} objectives', style: TextStyle(fontSize: 11, color: subject.color)),
                      ]),
                    ])),
                    Icon(Icons.play_circle_outline, color: subject.color, size: 28),
                  ])),
            );
          },
        )),
      ])),
    );
  }
}

// ─── LESSON SCREEN ────────────────────────────────────────────────────────────
class LessonScreen extends StatefulWidget {
  final Lesson lesson;
  final Subject subject;
  const LessonScreen({super.key, required this.lesson, required this.subject});
  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  final _ctrl   = TextEditingController();
  final _scroll = ScrollController();
  bool _aiLoading = false;
  bool _showChat = false;
  final List<Map<String, String>> _msgs = [];

  @override
  void initState() {
    super.initState();
    _msgs.add({'role': 'ai', 'text': 'Hi! I\'m FRONESIS AI. I\'m here to help you with "${widget.lesson.title}". Ask me anything!'});
  }

  Future<void> _send() async {
    if (_ctrl.text.trim().isEmpty) return;
    final msg = _ctrl.text.trim();
    setState(() { _msgs.add({'role': 'user', 'text': msg}); _ctrl.clear(); _aiLoading = true; });
    try {
      final history = _msgs.map((m) => {'role': m['role'] == 'ai' ? 'assistant' : 'user', 'content': m['text']!}).toList();
      final res = await ApiService.post('/ai/chat', {'message': msg, 'subject': widget.subject.name, 'conversation_history': history});
      setState(() => _msgs.add({'role': 'ai', 'text': res['response']}));
    } catch (_) {
      setState(() => _msgs.add({'role': 'ai', 'text': 'Sorry, could not connect. Please check your backend is running.'}));
    } finally {
      setState(() => _aiLoading = false);
      await Future.delayed(const Duration(milliseconds: 100));
      if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(child: Column(children: [
        // Header
        Container(color: widget.subject.color, padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
            child: Row(children: [
              GestureDetector(onTap: () => Navigator.pop(context), child: const Icon(Icons.arrow_back, color: Colors.white, size: 22)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.lesson.title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                Text(widget.subject.name, style: const TextStyle(color: Colors.white70, fontSize: 11)),
              ])),
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuizScreen(subject: widget.subject.name))),
                child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(8)),
                    child: const Text('Take Quiz', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600))),
              ),
            ])),

        Expanded(child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // Duration & Objectives
          Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: widget.subject.color.withOpacity(0.2))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(Icons.access_time, size: 14, color: widget.subject.color),
                  const SizedBox(width: 6),
                  Text(widget.lesson.duration, style: TextStyle(fontSize: 12, color: widget.subject.color, fontWeight: FontWeight.w600)),
                  const Spacer(),
                  Text(widget.lesson.description, style: const TextStyle(fontSize: 11, color: Color(0xFF6B5B8A))),
                ]),
                const SizedBox(height: 10),
                const Text('Learning Objectives:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: kPrimary)),
                const SizedBox(height: 6),
                ...widget.lesson.objectives.map((o) => Padding(padding: const EdgeInsets.only(bottom: 4), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.check_circle, size: 14, color: widget.subject.color),
                  const SizedBox(width: 8),
                  Expanded(child: Text(o, style: const TextStyle(fontSize: 12, color: Color(0xFF3A2060)))),
                ]))),
              ])),
          const SizedBox(height: 16),

          // Lesson Sections
          ...widget.lesson.sections.asMap().entries.map((entry) {
            final idx = entry.key;
            final sec = entry.value;
            return Container(margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: widget.subject.color.withOpacity(0.15))),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(color: widget.subject.color, borderRadius: const BorderRadius.vertical(top: Radius.circular(11))),
                      child: Row(children: [
                        Container(width: 22, height: 22, decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
                            child: Center(child: Text('${idx + 1}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)))),
                        const SizedBox(width: 10),
                        Expanded(child: Text(sec.heading, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700))),
                      ])),
                  Padding(padding: const EdgeInsets.all(14), child: Text(sec.content, style: const TextStyle(fontSize: 13, color: Color(0xFF3A2060), height: 1.6))),
                ]));
          }),

          const SizedBox(height: 8),
          // AI Chat Toggle
          GestureDetector(
            onTap: () => setState(() => _showChat = !_showChat),
            child: Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: kPrimary, borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  const Icon(Icons.auto_awesome, color: Colors.white70, size: 16),
                  const SizedBox(width: 10),
                  const Expanded(child: Text('Ask FRONESIS AI about this lesson', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600))),
                  Icon(_showChat ? Icons.expand_less : Icons.expand_more, color: Colors.white70),
                ])),
          ),

          if (_showChat) ...[
            const SizedBox(height: 8),
            Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: kPrimary.withOpacity(0.9), borderRadius: BorderRadius.circular(12)),
                child: Column(children: [
                  SizedBox(height: 160, child: ListView.builder(
                    controller: _scroll,
                    itemCount: _msgs.length + (_aiLoading ? 1 : 0),
                    itemBuilder: (_, i) {
                      if (i == _msgs.length) return const Padding(padding: EdgeInsets.all(8),
                          child: Row(children: [SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white54)), SizedBox(width: 8), Text('Thinking...', style: TextStyle(color: Colors.white54, fontSize: 11))]));
                      final m = _msgs[i]; final isAI = m['role'] == 'ai';
                      return Container(margin: const EdgeInsets.only(bottom: 6), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(color: isAI ? Colors.white12 : widget.subject.color, borderRadius: BorderRadius.circular(8)),
                          child: Text(m['text']!, style: const TextStyle(color: Colors.white, fontSize: 12, height: 1.4)));
                    },
                  )),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(child: TextField(controller: _ctrl, style: const TextStyle(color: Colors.white, fontSize: 12),
                        decoration: InputDecoration(hintText: 'Ask a question about this lesson...', hintStyle: const TextStyle(color: Colors.white38, fontSize: 12),
                            filled: true, fillColor: Colors.white12, border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), isDense: true),
                        onSubmitted: (_) => _send())),
                    const SizedBox(width: 8),
                    GestureDetector(onTap: _send, child: Container(width: 36, height: 36,
                        decoration: BoxDecoration(color: widget.subject.color, borderRadius: BorderRadius.circular(8)),
                        child: const Icon(Icons.send, color: Colors.white, size: 16))),
                  ]),
                ])),
          ],
          const SizedBox(height: 20),
        ]))),
      ])),
    );
  }
}

// ─── AI TUTOR SCREEN ──────────────────────────────────────────────────────────
class AITutorScreen extends StatefulWidget {
  const AITutorScreen({super.key});
  @override
  State<AITutorScreen> createState() => _AITutorScreenState();
}

class _AITutorScreenState extends State<AITutorScreen> {
  final _ctrl   = TextEditingController();
  final _scroll = ScrollController();
  bool _aiLoading = false;
  String _selectedSubject = 'General';
  final List<Map<String, String>> _msgs = [
    {'role': 'ai', 'text': 'Hello! I\'m your FRONESIS AI Tutor powered by Google Gemini. I can help you with any subject — Math, Science, English, Araling Panlipunan, and more!\n\nWhat would you like to learn today?'},
  ];

  final _quickPrompts = [
    'Explain photosynthesis simply',
    'Help me with fractions',
    'What is a thesis statement?',
    'Ano ang Katipunan?',
    'What is the quadratic formula?',
    'Explain DNA structure',
  ];

  Future<void> _send([String? quickMsg]) async {
    final msg = quickMsg ?? _ctrl.text.trim();
    if (msg.isEmpty) return;
    setState(() { _msgs.add({'role': 'user', 'text': msg}); _ctrl.clear(); _aiLoading = true; });
    try {
      final history = _msgs.map((m) => {'role': m['role'] == 'ai' ? 'assistant' : 'user', 'content': m['text']!}).toList();
      final res = await ApiService.post('/ai/chat', {'message': msg, 'subject': _selectedSubject, 'conversation_history': history});
      setState(() => _msgs.add({'role': 'ai', 'text': res['response']}));
    } catch (_) {
      setState(() => _msgs.add({'role': 'ai', 'text': 'Sorry, I could not connect to the backend. Please make sure it is running at localhost:8000.'}));
    } finally {
      setState(() => _aiLoading = false);
      await Future.delayed(const Duration(milliseconds: 100));
      if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(child: Column(children: [
        Container(color: kPrimary, padding: const EdgeInsets.fromLTRB(20, 16, 20, 14), child: Column(children: [
          Row(children: [
            Container(width: 40, height: 40, decoration: BoxDecoration(color: kAccent, borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.auto_awesome, color: Colors.white, size: 20)),
            const SizedBox(width: 12),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('FRONESIS AI Tutor', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
              Text('Powered by Google Gemini', style: TextStyle(color: Colors.white54, fontSize: 11)),
            ])),
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: kGreen.withOpacity(0.3), borderRadius: BorderRadius.circular(6)),
                child: const Row(children: [
                  Icon(Icons.circle, color: Color(0xFF4CAF50), size: 8),
                  SizedBox(width: 4),
                  Text('Online', style: TextStyle(color: Colors.white70, fontSize: 11)),
                ])),
          ]),
          const SizedBox(height: 10),
          SizedBox(height: 32, child: ListView(scrollDirection: Axis.horizontal, children: [
            'General','Mathematics','Science','English','Araling Panlipunan','ICT','Chemistry',
          ].map((s) => GestureDetector(
            onTap: () => setState(() => _selectedSubject = s),
            child: Container(margin: const EdgeInsets.only(right: 8), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: _selectedSubject == s ? kAccent : Colors.white12, borderRadius: BorderRadius.circular(16)),
                child: Text(s, style: TextStyle(color: _selectedSubject == s ? Colors.white : Colors.white60, fontSize: 11, fontWeight: FontWeight.w600))),
          )).toList())),
        ])),

        Expanded(child: ListView.builder(
          controller: _scroll, padding: const EdgeInsets.all(16),
          itemCount: _msgs.length + (_aiLoading ? 1 : 0),
          itemBuilder: (_, i) {
            if (i == _msgs.length) return const Align(alignment: Alignment.centerLeft,
                child: Padding(padding: EdgeInsets.only(bottom: 10),
                    child: Row(children: [SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: kPrimary)), SizedBox(width: 8), Text('FRONESIS is thinking...', style: TextStyle(color: Color(0xFF6B5B8A), fontSize: 12))])));
            final m = _msgs[i]; final isAI = m['role'] == 'ai';
            return Align(
              alignment: isAI ? Alignment.centerLeft : Alignment.centerRight,
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isAI ? kPrimary : kAccent,
                  borderRadius: BorderRadius.only(topLeft: const Radius.circular(14), topRight: const Radius.circular(14),
                      bottomLeft: Radius.circular(isAI ? 4 : 14), bottomRight: Radius.circular(isAI ? 14 : 4)),
                ),
                child: Text(m['text']!, style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.5)),
              ),
            );
          },
        )),

        // Quick prompts
        if (_msgs.length <= 2) SizedBox(height: 44, child: ListView(
          scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16),
          children: _quickPrompts.map((p) => GestureDetector(
            onTap: () => _send(p),
            child: Container(margin: const EdgeInsets.only(right: 8, bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: kPrimary.withOpacity(0.08), borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: kPrimary.withOpacity(0.2))),
                child: Text(p, style: const TextStyle(fontSize: 11, color: kPrimary, fontWeight: FontWeight.w500))),
          )).toList())),

        Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), color: Colors.white,
            child: Row(children: [
              Expanded(child: TextField(controller: _ctrl,
                  decoration: InputDecoration(hintText: 'Ask anything about $_selectedSubject...', hintStyle: const TextStyle(color: Color(0xFF9080B0), fontSize: 13),
                      filled: true, fillColor: kBg, border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), isDense: true),
                  onSubmitted: (_) => _send())),
              const SizedBox(width: 8),
              GestureDetector(onTap: () => _send(), child: Container(width: 42, height: 42,
                  decoration: BoxDecoration(color: kAccent, borderRadius: BorderRadius.circular(21)),
                  child: const Icon(Icons.send, color: Colors.white, size: 18))),
            ])),
      ])),
    );
  }
}

// ─── QUIZ SCREEN ──────────────────────────────────────────────────────────────
class QuizScreen extends StatefulWidget {
  final String subject;
  const QuizScreen({super.key, required this.subject});
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<dynamic> _questions = [];
  List<int?> _answers = [];
  bool _loading = true;
  bool _submitted = false;
  int _score = 0;
  int _currentQ = 0;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final res = await ApiService.get('/quiz/${widget.subject}');
      setState(() { _questions = res['questions']; _answers = List.filled(_questions.length, null); _loading = false; });
    } catch (_) { setState(() => _loading = false); }
  }

  Future<void> _submit() async {
    if (_answers.contains(null)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please answer all questions first!')));
      return;
    }
    try {
      final res = await ApiService.post('/quiz/submit', {'subject': widget.subject, 'quiz_id': 1, 'answers': _answers});
      setState(() { _score = res['score']; _submitted = true; });
    } catch (_) { setState(() { _score = 0; _submitted = true; }); }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(backgroundColor: kBg, body: Center(child: CircularProgressIndicator(color: kAccent)));
    if (_submitted) return _results();
    if (_questions.isEmpty) return Scaffold(backgroundColor: kBg,
        body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Text('No quiz available', style: TextStyle(color: kPrimary, fontSize: 16)),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(backgroundColor: kAccent), child: const Text('Go Back', style: TextStyle(color: Colors.white))),
        ])));

    final q = _questions[_currentQ];
    final opts = [q['option_a'], q['option_b'], q['option_c'], q['option_d']];

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(child: Column(children: [
        Container(color: kPrimary, padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
            child: Row(children: [
              GestureDetector(onTap: () => Navigator.pop(context), child: const Icon(Icons.arrow_back, color: Colors.white, size: 22)),
              const SizedBox(width: 12),
              Expanded(child: Text('${widget.subject} Quiz', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700))),
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(8)),
                  child: Text('${_currentQ + 1} / ${_questions.length}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600))),
            ])),
        Padding(padding: const EdgeInsets.all(16),
            child: ClipRRect(borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(value: (_currentQ + 1) / _questions.length,
                    backgroundColor: const Color(0xFFD3D1C7), valueColor: const AlwaysStoppedAnimation<Color>(kAccent), minHeight: 6))),
        Expanded(child: SingleChildScrollView(padding: const EdgeInsets.symmetric(horizontal: 20), child: Column(children: [
          Container(width: double.infinity, padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: kPrimary, borderRadius: BorderRadius.circular(14)),
              child: Text(q['question'] as String, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600, height: 1.4))),
          const SizedBox(height: 20),
          ...List.generate(4, (i) {
            final sel = _answers[_currentQ] == i;
            return GestureDetector(
              onTap: () => setState(() => _answers[_currentQ] = i),
              child: Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: sel ? kAccent : Colors.white, borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: sel ? kAccent : const Color(0xFFE0D8F0), width: sel ? 2 : 1)),
                  child: Row(children: [
                    Container(width: 28, height: 28, decoration: BoxDecoration(color: sel ? Colors.white : kBg, shape: BoxShape.circle),
                        child: Center(child: Text(['A','B','C','D'][i], style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: sel ? kAccent : kPrimary)))),
                    const SizedBox(width: 12),
                    Expanded(child: Text(opts[i] as String, style: TextStyle(fontSize: 13, color: sel ? Colors.white : kPrimary, fontWeight: FontWeight.w500))),
                  ])),
            );
          }),
        ]))),
        Padding(padding: const EdgeInsets.all(20), child: Row(children: [
          if (_currentQ > 0) ...[
            Expanded(child: OutlinedButton(onPressed: () => setState(() => _currentQ--),
                style: OutlinedButton.styleFrom(foregroundColor: kPrimary, side: const BorderSide(color: kPrimary),
                    padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: const Text('Previous'))),
            const SizedBox(width: 12),
          ],
          Expanded(child: ElevatedButton(
              onPressed: _currentQ < _questions.length - 1 ? () => setState(() => _currentQ++) : _submit,
              style: ElevatedButton.styleFrom(backgroundColor: kAccent, foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: Text(_currentQ < _questions.length - 1 ? 'Next Question' : 'Submit Quiz', style: const TextStyle(fontWeight: FontWeight.w700)))),
        ])),
      ])),
    );
  }

  Widget _results() {
    final passed = _score >= 75;
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(children: [
        const SizedBox(height: 20),
        Container(width: 100, height: 100, decoration: BoxDecoration(color: passed ? kGreen : kAccent, shape: BoxShape.circle),
            child: Center(child: Text('$_score%', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)))),
        const SizedBox(height: 16),
        Text(passed ? '🎉 Great Job!' : '💪 Keep Practicing!', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: kPrimary)),
        Text(passed ? 'You passed the quiz!' : 'You need 75% to pass.', style: const TextStyle(fontSize: 14, color: Color(0xFF6B5B8A))),
        const SizedBox(height: 30),
        Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE0D8F0))),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Subject', style: TextStyle(color: Color(0xFF6B5B8A))),
                Text(widget.subject, style: const TextStyle(fontWeight: FontWeight.w700, color: kPrimary)),
              ]),
              const Divider(height: 20),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Your Score', style: TextStyle(color: Color(0xFF6B5B8A))),
                Text('$_score%', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22, color: passed ? kGreen : kAccent)),
              ]),
              const SizedBox(height: 10),
              ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: _score / 100,
                  backgroundColor: const Color(0xFFE0D8F0), valueColor: AlwaysStoppedAnimation<Color>(passed ? kGreen : kAccent), minHeight: 10)),
            ])),
        const SizedBox(height: 20),
        SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () => setState(() { _submitted = false; _currentQ = 0; _answers = List.filled(_questions.length, null); }),
            style: ElevatedButton.styleFrom(backgroundColor: kPrimary, foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text('Retake Quiz', style: TextStyle(fontWeight: FontWeight.w700)))),
        const SizedBox(height: 10),
        SizedBox(width: double.infinity, child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(foregroundColor: kPrimary, side: const BorderSide(color: kPrimary),
                padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text('Back to Lesson', style: TextStyle(fontWeight: FontWeight.w600)))),
      ]))),
    );
  }
}

// ─── PROFILE SCREEN ───────────────────────────────────────────────────────────
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _user;
  Map<String, dynamic>? _progress;
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final u = await ApiService.get('/auth/me');
      final p = await ApiService.get('/progress');
      setState(() { _user = u; _progress = p; _loading = false; });
    } catch (_) { setState(() => _loading = false); }
  }

  Future<void> _logout() async {
    await ApiService.clearToken();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  double _prog(String subject) {
    if (_progress == null) return 0;
    final list = _progress!['subjects'] as List? ?? [];
    final m = list.where((s) => s['subject'] == subject);
    if (m.isEmpty) return 0;
    return ((m.first['modules_done'] ?? 0) as int) / 8;
  }

  @override
  Widget build(BuildContext context) {
    final name  = _user?['name']  ?? 'Student';
    final grade = _user?['grade'] ?? 'Grade 10';
    final track = _user?['track'] ?? 'ALS Track';
    final email = _user?['email'] ?? '';
    final joined = _user?['created_at']?.toString().split('T').first ?? 'N/A';
    final totalDone = _progress?['total_modules_done'] ?? 0;
    final avgScore  = _progress?['overall_avg'] ?? 0;
    final streak    = _progress?['streak_days'] ?? 0;
    final subjects  = trackSubjects[track] ?? trackSubjects['ALS Track']!;

    if (_loading) return const Scaffold(backgroundColor: kBg, body: Center(child: CircularProgressIndicator(color: kAccent)));

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(child: SingleChildScrollView(child: Column(children: [

        // Profile Header
        Container(color: kPrimary, padding: const EdgeInsets.fromLTRB(20, 20, 20, 24), child: Column(children: [
          CircleAvatar(radius: 44, backgroundColor: kAccent,
              child: Text(name.isNotEmpty ? name[0].toUpperCase() : 'S',
                  style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800))),
          const SizedBox(height: 12),
          Text(name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(email, style: const TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 6),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _badge(grade, kAccent.withOpacity(0.4)),
            const SizedBox(width: 8),
            _badge(track, kGreen.withOpacity(0.4)),
            const SizedBox(width: 8),
            _badge('Joined $joined', Colors.white12),
          ]),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _profileStat('$totalDone', 'Modules'),
            _divider(),
            _profileStat('$avgScore%', 'Avg Score'),
            _divider(),
            _profileStat('$streak', 'Day Streak'),
            _divider(),
            _profileStat('${subjects.length}', 'Subjects'),
          ]),
        ])),

        Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // Achievements
          _sectionTitle('Achievements'),
          const SizedBox(height: 10),
          SizedBox(height: 90, child: ListView(scrollDirection: Axis.horizontal, children: [
            _achievementCard('🎓', 'Enrolled', 'Started your journey', true),
            _achievementCard('📚', 'First Lesson', 'Complete 1 lesson', totalDone >= 1),
            _achievementCard('🔥', '3-Day Streak', 'Study 3 days in a row', streak >= 3),
            _achievementCard('⭐', 'High Scorer', 'Get 80%+ on a quiz', avgScore >= 80),
            _achievementCard('🏆', 'Module Master', 'Complete 10 modules', totalDone >= 10),
            _achievementCard('💡', 'AI Learner', 'Use AI Tutor 5 times', false),
          ])),
          const SizedBox(height: 20),

          // ── Subject Progress ──
          _sectionTitle('Subject Progress'),
          const SizedBox(height: 10),
          Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE0D8F0))),
              child: Column(children: subjects.map((s) => Padding(padding: const EdgeInsets.only(bottom: 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(s.icon, style: const TextStyle(fontSize: 16)),
                  const SizedBox(width: 8),
                  Expanded(child: Text(s.name, style: const TextStyle(fontSize: 13, color: kPrimary, fontWeight: FontWeight.w600))),
                  Text('${(_prog(s.name) * 100).toInt()}%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: s.color)),
                ]),
                const SizedBox(height: 6),
                ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(
                    value: _prog(s.name), backgroundColor: const Color(0xFFE0D8F0),
                    valueColor: AlwaysStoppedAnimation<Color>(s.color), minHeight: 8)),
                const SizedBox(height: 4),
                Text('${(_prog(s.name) * s.lessons.length).toInt()} of ${s.lessons.length} lessons completed',
                    style: const TextStyle(fontSize: 10, color: Color(0xFF9080B0))),
              ]))).toList())),
          const SizedBox(height: 20),

          // ── Account Info ──
          _sectionTitle('Account'),
          const SizedBox(height: 10),
          ...[
            {'icon': Icons.person_outline,        'label': 'Edit Profile',    'sub': name,        'logout': false, 'color': kPrimary},
            {'icon': Icons.school_outlined,        'label': 'My Track',        'sub': track,       'logout': false, 'color': kGreen},
            {'icon': Icons.notifications_outlined, 'label': 'Notifications',   'sub': 'Enabled',   'logout': false, 'color': kBlue},
            {'icon': Icons.language_outlined,      'label': 'Language',        'sub': 'English',   'logout': false, 'color': kBrown},
            {'icon': Icons.help_outline,           'label': 'Help & Support',  'sub': 'FAQs',      'logout': false, 'color': kPrimary},
            {'icon': Icons.logout,                 'label': 'Log Out',         'sub': 'See you soon!', 'logout': true, 'color': kAccent},
          ].map((s) => Container(margin: const EdgeInsets.only(bottom: 8),
              child: Material(color: Colors.white, borderRadius: BorderRadius.circular(10),
                  child: InkWell(borderRadius: BorderRadius.circular(10), onTap: (s['logout'] as bool) ? _logout : () {},
                      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), child: Row(children: [
                        Container(width: 36, height: 36, decoration: BoxDecoration(color: (s['color'] as Color).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                            child: Icon(s['icon'] as IconData, color: s['color'] as Color, size: 18)),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(s['label'] as String, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: (s['logout'] as bool) ? kAccent : kPrimary)),
                          Text(s['sub'] as String, style: const TextStyle(fontSize: 11, color: Color(0xFF9080B0))),
                        ])),
                        Icon(Icons.chevron_right, color: (s['color'] as Color).withOpacity(0.5), size: 18),
                      ])))))),
          const SizedBox(height: 8),
          Center(child: Text('FRONESIS AI v1.0.0 · Made for Filipino Students', style: TextStyle(fontSize: 10, color: Colors.grey.shade400))),
          const SizedBox(height: 20),
        ])),
      ]))),
    );
  }

  Widget _badge(String t, Color c) => Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(10)),
      child: Text(t, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)));

  Widget _profileStat(String v, String l) => Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Column(children: [
    Text(v, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
    Text(l, style: const TextStyle(color: Colors.white54, fontSize: 10)),
  ]));

  Widget _divider() => Container(width: 1, height: 28, color: Colors.white24);

  Widget _sectionTitle(String t) => Text(t.toUpperCase(),
      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: kPrimary, letterSpacing: 0.7));

  Widget _achievementCard(String emoji, String title, String desc, bool earned) => Container(
      width: 100, margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: earned ? kPrimary : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: earned ? kPrimary : const Color(0xFFE0D8F0)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(emoji, style: TextStyle(fontSize: 20, color: earned ? null : const Color(0xFFD0D0D0))),
        const Spacer(),
        Text(title, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: earned ? Colors.white : const Color(0xFF9080B0))),
        Text(desc, style: TextStyle(fontSize: 9, color: earned ? Colors.white60 : const Color(0xFFB0B0B0)), maxLines: 1, overflow: TextOverflow.ellipsis),
      ]));
}
