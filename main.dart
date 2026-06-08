import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const FronesisApp());

const kPrimary = Color(0xFF2A1A50);
const kAccent  = Color(0xFFD85A30);
const kBg      = Color(0xFFF0EEF8);
const kPurple  = Color(0xFFB0A0D8);
const kGreen   = Color(0xFF0F6E56);
const kBlue    = Color(0xFF185FA5);
const kBrown   = Color(0xFF854F0B);
const kPink    = Color(0xFF993556);
const kTeal    = Color(0xFF0D7377);
const kIndigo  = Color(0xFF3D3580);
const kOrange  = Color(0xFFD4530A);
const kRed     = Color(0xFF8B1A1A);

// ─── MODELS ───────────────────────────────────────────────────────────────────
class Lesson {
  final String title, duration, description;
  final List<String> objectives;
  final List<LessonSection> sections;
  Lesson({required this.title, required this.duration, required this.description, required this.objectives, required this.sections});
}

class LessonSection {
  final String heading, content;
  LessonSection({required this.heading, required this.content});
}

class Subject {
  final String icon, name;
  final Color color;
  final List<Lesson> lessons;
  Subject({required this.icon, required this.name, required this.color, required this.lessons});
}

// ─── GRADE HELPERS ────────────────────────────────────────────────────────────
bool isJuniorHigh(String grade) => ['Grade 7','Grade 8','Grade 9','Grade 10'].contains(grade);
bool isSeniorHigh(String grade) => ['Grade 11','Grade 12'].contains(grade);

List<String> getTracksForGrade(String grade) {
  if (isJuniorHigh(grade)) return ['Junior High School'];
  return ['ALS Track', 'STEM Track', 'TESDA Track'];
}

String getDefaultTrack(String grade) => isJuniorHigh(grade) ? 'Junior High School' : 'ALS Track';

List<Subject> getSubjectsForGrade(String grade, String track) {
  if (isJuniorHigh(grade)) return juniorHighSubjects[grade] ?? jhGrade7;
  return trackSubjects[track] ?? trackSubjects['ALS Track']!;
}

// ─── JUNIOR HIGH SUBJECTS (Grade 7–10) ────────────────────────────────────────
final List<Subject> jhGrade7 = [
  Subject(icon: '📐', name: 'Mathematics', color: kAccent, lessons: [
    Lesson(title: 'Sets and Real Numbers', duration: '30 min', description: 'Introduction to sets, subsets and the real number system.',
      objectives: ['Define sets and subsets', 'Identify real number types', 'Perform operations on sets'],
      sections: [
        LessonSection(heading: 'What is a Set?', content: 'A set is a well-defined collection of objects called elements.\n\nExamples:\n• A = {1, 2, 3, 4, 5} — a set of numbers\n• B = {a, e, i, o, u} — a set of vowels\n• C = {red, blue, green} — a set of colors\n\nWe use curly braces {} to write sets. Each element is separated by a comma.'),
        LessonSection(heading: 'Types of Real Numbers', content: 'Real numbers include:\n\n• Natural Numbers: 1, 2, 3, 4... (counting numbers)\n• Whole Numbers: 0, 1, 2, 3... (natural + zero)\n• Integers: ...-2, -1, 0, 1, 2... (positive and negative)\n• Rational Numbers: can be written as a fraction (1/2, 0.75)\n• Irrational Numbers: cannot be written as a fraction (π, √2)\n\nAll of these together make up the Real Number System.'),
        LessonSection(heading: 'Set Operations', content: 'Union (∪): combines all elements of two sets\nA = {1,2,3}, B = {3,4,5}\nA ∪ B = {1,2,3,4,5}\n\nIntersection (∩): elements common to both sets\nA ∩ B = {3}\n\nDifference (−): elements in one set but not the other\nA − B = {1,2}'),
      ]),
    Lesson(title: 'Algebraic Expressions', duration: '35 min', description: 'Translating verbal phrases to algebraic expressions and simplifying.',
      objectives: ['Translate phrases to expressions', 'Identify terms and coefficients', 'Simplify like terms'],
      sections: [
        LessonSection(heading: 'What is an Algebraic Expression?', content: 'An algebraic expression uses variables (letters) and numbers combined with operations.\n\nExamples:\n• 3x + 5 (3 times a number plus 5)\n• 2y − 7 (twice a number minus 7)\n• x² + 2x + 1\n\nParts of an expression:\n• Variable: x, y, n (unknown value)\n• Coefficient: the number before the variable (3 in 3x)\n• Constant: a fixed number (5 in 3x + 5)\n• Term: each part separated by + or − (3x and 5 are terms)'),
        LessonSection(heading: 'Simplifying Expressions', content: 'Combine LIKE TERMS — terms with the same variable and exponent.\n\nExample: 3x + 5x = 8x\n         4y − y = 3y\n         2x + 3y + x = 3x + 3y\n\nYou CANNOT combine unlike terms:\n3x + 2y ≠ 5xy (different variables)'),
      ]),
  ]),
  Subject(icon: '🔬', name: 'Science', color: kBlue, lessons: [
    Lesson(title: 'Matter and Its Properties', duration: '30 min', description: 'Classify matter based on physical and chemical properties.',
      objectives: ['Define matter', 'Classify physical vs chemical properties', 'Identify pure substances and mixtures'],
      sections: [
        LessonSection(heading: 'What is Matter?', content: 'Matter is anything that has mass and takes up space. Everything around us is made of matter — the air we breathe, the water we drink, the food we eat.\n\nMatter exists in 3 main states:\n• Solid — definite shape and volume (ice, rock, wood)\n• Liquid — definite volume, no definite shape (water, juice)\n• Gas — no definite shape or volume (oxygen, steam)\n\nA 4th state called plasma exists in stars and lightning.'),
        LessonSection(heading: 'Physical vs Chemical Properties', content: 'Physical Properties — can be observed WITHOUT changing the substance:\n• Color, shape, size\n• Density, mass, volume\n• Melting point, boiling point\n• Hardness, texture\n\nChemical Properties — describe how a substance CHANGES into a new substance:\n• Flammability (can it burn?)\n• Reactivity with water or acid\n• Ability to rust or corrode\n• Toxicity'),
      ]),
    Lesson(title: 'Living Things and Their Environment', duration: '35 min', description: 'Understand ecosystems, food chains and how organisms interact.',
      objectives: ['Define ecosystem components', 'Construct a food chain', 'Explain energy flow'],
      sections: [
        LessonSection(heading: 'What is an Ecosystem?', content: 'An ecosystem is a community of living organisms interacting with their non-living environment.\n\nBiotic factors (living):\n• Producers — plants, algae (make own food)\n• Consumers — animals (eat other organisms)\n• Decomposers — bacteria, fungi (break down dead matter)\n\nAbiotic factors (non-living):\n• Sunlight, water, soil, temperature, air'),
        LessonSection(heading: 'Food Chains and Food Webs', content: 'A food chain shows the flow of energy from one organism to another.\n\nExample Philippine food chain:\nSunlight → Palay (rice) → Daga (rat) → Ahas (snake) → Agila (eagle)\n\nArrows show the direction of energy flow.\n\nA food WEB is many food chains connected together — it shows a more realistic picture of feeding relationships in an ecosystem.'),
      ]),
  ]),
  Subject(icon: '📖', name: 'English', color: kGreen, lessons: [
    Lesson(title: 'Communication Skills', duration: '30 min', description: 'Develop effective verbal and written communication.',
      objectives: ['Identify types of communication', 'Practice active listening', 'Write clear sentences'],
      sections: [
        LessonSection(heading: 'Types of Communication', content: 'Verbal Communication — using words (speaking and writing)\n• Oral: conversations, speeches, presentations\n• Written: letters, essays, text messages\n\nNon-verbal Communication — without words\n• Body language: posture, gestures\n• Facial expressions\n• Eye contact\n• Tone of voice\n\nEffective communication requires BOTH verbal and non-verbal skills.'),
        LessonSection(heading: 'Active Listening', content: 'Active listening means fully concentrating on what someone is saying.\n\nTips for active listening:\n1. Make eye contact with the speaker\n2. Do not interrupt\n3. Nod to show understanding\n4. Ask clarifying questions\n5. Summarize what you heard\n\n"Nakikinig ka ba?" (Are you listening?) — a common question in Filipino classrooms!'),
      ]),
    Lesson(title: 'Academic Reading Strategies', duration: '35 min', description: 'Learn SQ3R and other reading strategies for school.',
      objectives: ['Apply SQ3R method', 'Identify text structures', 'Take effective notes'],
      sections: [
        LessonSection(heading: 'SQ3R Reading Method', content: 'SQ3R helps you understand and remember what you read:\n\nS — Survey: Skim headings, pictures, and summaries first\nQ — Question: Turn headings into questions (What is...? Why does...?)\nR — Read: Read to find answers to your questions\nR — Recite: Close the book and recall key points\nR — Review: Go back and check your understanding\n\nThis method is very effective for studying Science and Araling Panlipunan textbooks.'),
      ]),
  ]),
  Subject(icon: '🇵🇭', name: 'Filipino', color: kRed, lessons: [
    Lesson(title: 'Komunikasyon sa Filipino', duration: '30 min', description: 'Pag-unawa sa iba\'t ibang anyo ng komunikasyon sa wikang Filipino.',
      objectives: ['Tukuyin ang mga anyo ng komunikasyon', 'Gamitin ang wastong wika', 'Sumulat ng maikling talata'],
      sections: [
        LessonSection(heading: 'Ano ang Komunikasyon?', content: 'Ang komunikasyon ay ang pagpapalitan ng impormasyon, ideya, o damdamin sa pagitan ng dalawa o higpang tao.\n\nMga Uri ng Komunikasyon:\n• Pasalita — pakikipag-usap, talumpati, talakayan\n• Pasulat — liham, sanaysay, balita\n• Di-berbal — kilos, galaw, ekspresyon ng mukha\n\nSa paaralan, ginagamit natin ang lahat ng uri ng komunikasyon araw-araw.'),
        LessonSection(heading: 'Mga Bahagi ng Komunikasyon', content: 'Ang proseso ng komunikasyon ay may mga sumusunod na bahagi:\n\n1. Nagpadala (Sender) — ang nagbibigay ng mensahe\n2. Mensahe (Message) — ang impormasyong ibinabahagi\n3. Channel — ang paraan ng pagpapadala (boses, papel, telepono)\n4. Tatanggap (Receiver) — ang tumatanggap ng mensahe\n5. Feedback — ang tugon ng tatanggap\n\nHalimbawa: Tinuturuan ng guro ang mga estudyante. Ang guro ang nagpadala, ang aralin ang mensahe, ang pagsasalita ang channel.'),
      ]),
    Lesson(title: 'Panitikang Pilipino', duration: '35 min', description: 'Pag-aaral ng mga uri ng panitikang Pilipino at kanilang kahalagahan.',
      objectives: ['Tukuyin ang mga uri ng panitikan', 'Suriin ang isang maikling kwento', 'Kilalanin ang mga elemento ng panitikan'],
      sections: [
        LessonSection(heading: 'Mga Uri ng Panitikan', content: 'Ang panitikan ay ang sining ng pagsulat na nagpapahayag ng damdamin at karanasan ng tao.\n\nMga Uri:\n• Tulang Liriko — nagpapahayag ng damdamin (haiku, soneto, awit)\n• Epiko — mahabang tula tungkol sa mga bayani (Ibong Adarna, Florante at Laura)\n• Maikling Kwento — maikling prosa na may iisang tema\n• Nobela — mahabang prosa na may maraming tauhan at pangyayari\n• Dula — akdang para sa entablado\n\nAng mga akdang ni Jose Rizal (Noli Me Tangere at El Filibusterismo) ay mga halimbawa ng nobelang Pilipino.'),
      ]),
  ]),
  Subject(icon: '🌍', name: 'Araling Panlipunan', color: kBrown, lessons: [
    Lesson(title: 'Asya: Heograpiya at Kalikasan', duration: '35 min', description: 'Pag-aaral ng heograpiya, klima at natural na yaman ng Asya.',
      objectives: ['Ilarawan ang heograpiya ng Asya', 'Tukuyin ang mga rehiyon', 'Ipaliwanag ang kahalagahan ng natural na yaman'],
      sections: [
        LessonSection(heading: 'Heograpiya ng Asya', content: 'Ang Asya ang pinakamalaking kontinente sa mundo.\n\nMga katotohanan:\n• Sumasaklaw sa 30% ng kabuuang lupain ng Mundo\n• May 48 bansa\n• Tahanan ng mahigit 4.5 bilyong tao (60% ng populasyon ng Mundo)\n• Pinakamataas na bundok: Mt. Everest (8,849 m)\n• Pinakamahabang ilog: Yangtze River (China)\n\nAng Pilipinas ay bahagi ng Timog-Silangang Asya.'),
        LessonSection(heading: 'Mga Rehiyon ng Asya', content: 'Ang Asya ay nahahati sa 6 na rehiyon:\n\n1. Silangang Asya — China, Japan, Korea\n2. Timog-Silangang Asya — Pilipinas, Indonesia, Thailand\n3. Timog Asya — India, Pakistan, Bangladesh\n4. Kanlurang Asya — Saudi Arabia, Iraq, Israel\n5. Gitnang Asya — Kazakhstan, Uzbekistan\n6. Hilagang Asya — Siberia (Russia)\n\nAng bawat rehiyon ay may natatanging kultura, wika at tradisyon.'),
      ]),
  ]),
  Subject(icon: '🙏', name: 'ESP', color: kPurple, lessons: [
    Lesson(title: 'Pagpapahalaga sa Sarili', duration: '25 min', description: 'Paunlarin ang positibong pagpapahalaga sa sarili at pagtitiwala.',
      objectives: ['Tukuyin ang sariling kalakasan at kahinaan', 'Paunlarin ang self-confidence', 'Ipakita ang tamang pag-uugali'],
      sections: [
        LessonSection(heading: 'Ano ang Self-Concept?', content: 'Ang self-concept ay kung paano mo tinitingnan ang iyong sarili — ang iyong mga katangian, kakayahan, at pagpapahalaga.\n\nMga bahagi ng self-concept:\n• Pisikal — hitsura at katawan\n• Intelektwal — talino at kakayahan\n• Emosyonal — damdamin at reaksyon\n• Sosyal — relasyon sa ibang tao\n\nMahalaga ang positibong self-concept para maging masaya at matagumpay sa buhay.'),
        LessonSection(heading: 'Pagpapaunlad ng Self-Esteem', content: 'Ang self-esteem ay ang halaga na ibinibigay mo sa iyong sarili.\n\nParaan ng pagpapaunlad ng self-esteem:\n1. Kilalanin ang iyong mga kalakasan\n2. Tanggapin ang iyong mga kahinaan at pagsikapang mapabuti\n3. Huwag ikumpara ang sarili sa iba\n4. Maghanap ng mga aktibidad na iyong natatamasa\n5. Palibutan ang sarili ng mga taong nagmamalasakit sa iyo\n6. Magpasalamat sa mga blessings sa buhay'),
      ]),
  ]),
  Subject(icon: '🎵', name: 'MAPEH', color: kTeal, lessons: [
    Lesson(title: 'Music: Elements of Music', duration: '30 min', description: 'Understand the basic elements that make up music.',
      objectives: ['Identify elements of music', 'Distinguish rhythm from melody', 'Appreciate Philippine folk music'],
      sections: [
        LessonSection(heading: 'Elements of Music', content: 'Music is made up of these basic elements:\n\n• Rhythm — the pattern of beats and timing\n• Melody — the tune or musical line you can hum\n• Harmony — two or more notes played together\n• Dynamics — loudness (forte = loud, piano = soft)\n• Tempo — speed of the music (allegro = fast, adagio = slow)\n• Timbre — the unique "color" or quality of a sound\n• Form — the structure of a piece (verse, chorus, bridge)'),
        LessonSection(heading: 'Philippine Folk Music', content: 'The Philippines has a rich tradition of folk music:\n\n• Kundiman — romantic love songs in Filipino\n  Famous: "Bayan Ko," "Dahil Sa Iyo"\n• Harana — traditional serenade\n• Rondalla — ensemble using string instruments\n• OPM (Original Pilipino Music) — modern Philippine pop\n\nTraditional instruments:\n• Kulintang — set of gongs\n• Kudyapi — two-stringed lute\n• Gangsa — flat gong used by Cordillera peoples'),
      ]),
    Lesson(title: 'Physical Education: Fitness and Health', duration: '30 min', description: 'Components of physical fitness and their importance.',
      objectives: ['Identify health-related fitness components', 'Perform fitness tests', 'Create a simple fitness plan'],
      sections: [
        LessonSection(heading: 'Components of Physical Fitness', content: 'Health-Related Fitness Components:\n\n1. Cardiovascular Endurance — ability of heart and lungs to sustain exercise\n   (Running, swimming, cycling)\n\n2. Muscular Strength — maximum force a muscle can produce\n   (Push-ups, lifting weights)\n\n3. Muscular Endurance — ability to repeat muscle contractions\n   (Sit-ups, planking)\n\n4. Flexibility — range of motion of joints\n   (Stretching, yoga)\n\n5. Body Composition — ratio of fat to lean body mass'),
      ]),
  ]),
  Subject(icon: '🔧', name: 'TLE', color: kOrange, lessons: [
    Lesson(title: 'Introduction to TLE', duration: '25 min', description: 'Overview of Technology and Livelihood Education and its importance.',
      objectives: ['Define TLE and its components', 'Identify career opportunities', 'Understand workplace safety'],
      sections: [
        LessonSection(heading: 'What is TLE?', content: 'Technology and Livelihood Education (TLE) prepares students for practical skills and future careers.\n\nFour areas of TLE:\n1. Home Economics — cooking, sewing, caregiving\n2. Agri-Fishery Arts — farming, animal raising, fishing\n3. Industrial Arts — woodworking, electrical, plumbing\n4. ICT (Information and Communications Technology) — computer skills, programming\n\nTLE helps students develop practical skills they can use for employment or entrepreneurship after school.'),
        LessonSection(heading: 'Workplace Safety', content: 'Safety is the most important rule in any TLE class or workplace.\n\nGeneral Safety Rules:\n• Always wear appropriate PPE (Personal Protective Equipment)\n• Keep work area clean and organized\n• Never use tools or equipment without proper training\n• Report accidents or hazards immediately\n• Follow instructions carefully\n• Do not distract others while they are working\n\nRemember: Safety first, always!'),
      ]),
    Lesson(title: 'Basic Computer Skills', duration: '35 min', description: 'Fundamental computer skills for Grade 7 students.',
      objectives: ['Navigate an operating system', 'Use basic office applications', 'Practice internet safety'],
      sections: [
        LessonSection(heading: 'Parts of a Computer', content: 'Input devices — send data to the computer:\n• Keyboard — type text and commands\n• Mouse — point and click\n• Microphone — record sound\n• Camera/Webcam — capture images\n\nOutput devices — receive data from the computer:\n• Monitor — display visuals\n• Speakers — play sound\n• Printer — produce hard copies\n\nStorage devices:\n• Hard Drive/SSD — permanent storage\n• USB Flash Drive — portable storage\n• RAM — temporary working memory'),
        LessonSection(heading: 'Internet Safety', content: 'Being safe online is very important, especially for young students.\n\nDo\'s:\n✓ Use strong passwords\n✓ Keep personal info private\n✓ Report cyberbullying to a trusted adult\n✓ Think before you post\n✓ Use trusted websites\n\nDon\'ts:\n✗ Share passwords with anyone\n✗ Meet strangers you met online\n✗ Post your home address or school\n✗ Click on suspicious links\n✗ Download files from unknown sources'),
      ]),
  ]),
];

final List<Subject> jhGrade8 = [
  Subject(icon: '📐', name: 'Mathematics', color: kAccent, lessons: [
    Lesson(title: 'Linear Equations and Inequalities', duration: '35 min', description: 'Solve linear equations and inequalities in one variable.',
      objectives: ['Solve linear equations', 'Graph solutions on a number line', 'Apply to real-world problems'],
      sections: [
        LessonSection(heading: 'Solving Linear Equations', content: 'A linear equation has one variable with no exponents.\n\nSteps to solve:\n1. Simplify both sides\n2. Move variables to one side\n3. Move constants to the other side\n4. Divide to find the variable\n\nExample: 2x + 3 = 11\n2x = 11 - 3\n2x = 8\nx = 4\n\nCheck: 2(4) + 3 = 8 + 3 = 11 ✓'),
        LessonSection(heading: 'Linear Inequalities', content: 'Inequalities use >, <, ≥, ≤ instead of =.\n\nExample: 2x + 1 > 5\n2x > 4\nx > 2\n\nSolution: all numbers greater than 2\nGraph: open circle at 2, arrow pointing right →\n\nIMPORTANT: When multiplying or dividing by a NEGATIVE number, FLIP the inequality sign!\n-2x < 6\nx > -3 (sign flipped!)'),
      ]),
  ]),
  Subject(icon: '🔬', name: 'Science', color: kBlue, lessons: [
    Lesson(title: 'Force, Motion and Energy', duration: '35 min', description: 'Understand Newton\'s Laws of Motion and types of energy.',
      objectives: ['State Newton\'s 3 Laws', 'Calculate force and acceleration', 'Distinguish kinetic from potential energy'],
      sections: [
        LessonSection(heading: 'Newton\'s Three Laws of Motion', content: '1st Law (Law of Inertia):\nAn object at rest stays at rest; an object in motion stays in motion unless acted upon by an external force.\nExample: A ball stays still until you kick it.\n\n2nd Law (F = ma):\nForce = Mass × Acceleration\nA heavier object needs more force to accelerate.\nExample: Pushing a jeepney is harder than pushing a bike.\n\n3rd Law (Action-Reaction):\nFor every action, there is an equal and opposite reaction.\nExample: When you jump, you push the ground down — the ground pushes you up.'),
      ]),
  ]),
  Subject(icon: '📖', name: 'English', color: kGreen, lessons: [
    Lesson(title: 'Essay Writing', duration: '40 min', description: 'Structure and write a well-organized essay.',
      objectives: ['Write a thesis statement', 'Organize body paragraphs', 'Write an effective conclusion'],
      sections: [
        LessonSection(heading: 'Essay Structure', content: 'A basic essay has 3 parts:\n\n1. Introduction\n   • Hook — grab reader\'s attention\n   • Background information\n   • Thesis statement — your main argument\n\n2. Body Paragraphs (usually 3)\n   • Topic sentence\n   • Supporting evidence\n   • Analysis\n\n3. Conclusion\n   • Restate thesis\n   • Summarize key points\n   • Closing thought'),
      ]),
  ]),
  Subject(icon: '🇵🇭', name: 'Filipino', color: kRed, lessons: [
    Lesson(title: 'Pagbasa at Pagsulat', duration: '30 min', description: 'Paunlarin ang kasanayan sa pagbasa at pagsulat ng iba\'t ibang uri ng teksto.',
      objectives: ['Gamitin ang iba\'t ibang estratehiya sa pagbasa', 'Sumulat ng liham', 'Suriin ang mga teksto'],
      sections: [
        LessonSection(heading: 'Mga Estratehiya sa Pagbasa', content: 'Upang mas maunawaan ang isang teksto, gamitin ang mga estratehiyang ito:\n\n1. Skimming — mabilis na pagbasa para malaman ang pangunahing ideya\n2. Scanning — paghahanap ng tiyak na impormasyon\n3. Intensive Reading — maingat na pagbasa para sa detalye\n4. SQ3R — Survey, Question, Read, Recite, Review\n\nPaano suriin ang teksto:\n• Ano ang paksa?\n• Sino ang may-akda?\n• Ano ang layunin ng teksto?\n• Anong mga ebidensya ang ginamit?'),
      ]),
  ]),
  Subject(icon: '🌍', name: 'Araling Panlipunan', color: kBrown, lessons: [
    Lesson(title: 'Kasaysayan ng Pilipinas', duration: '35 min', description: 'Pag-aaral ng mga pangunahing pangyayari sa kasaysayan ng Pilipinas.',
      objectives: ['Tukuyin ang mga panahon ng kasaysayan', 'Ipaliwanag ang kolonyalismo', 'Kilalanin ang mga bayani'],
      sections: [
        LessonSection(heading: 'Prehistorikong Pilipinas', content: 'Bago dumating ang mga Espanyol, may sariling kultura na ang mga Pilipino.\n\n• Ang mga unang Pilipino ay nanggaling sa Timog-Silangang Asya\n• Nagkaroon ng pakikipagkalakalan sa Tsina, Japan, at India\n• May sariling sistema ng pagsulat — ang Alibata (Baybayin)\n• Ang lipunan ay binubuo ng mga Barangay na pinamumunuan ng Datu'),
        LessonSection(heading: 'Mga Bayaning Pilipino', content: 'Dr. Jose Rizal (1861-1896)\n• Pambansang bayani ng Pilipinas\n• Sumulat ng Noli Me Tangere at El Filibusterismo\n• Binaril sa Bagumbayan (Luneta) noong Disyembre 30, 1896\n\nAndres Bonifacio (1863-1897)\n• Itinatag ang Katipunan noong 1892\n• Kilala bilang "Ama ng Rebolusyong Pilipino"'),
      ]),
  ]),
  Subject(icon: '🙏', name: 'ESP', color: kPurple, lessons: [
    Lesson(title: 'Pamilya at Lipunan', duration: '25 min', description: 'Ang papel ng pamilya at indibidwal sa lipunan.',
      objectives: ['Ilarawan ang mga tungkulin sa pamilya', 'Ipakita ang responsibilidad sa komunidad', 'Paunlarin ang mabuting pakikipag-ugnayan'],
      sections: [
        LessonSection(heading: 'Ang Pamilya bilang Basic Unit ng Lipunan', content: 'Ang pamilya ang pinakamaliit na yunit ng lipunan. Dito natututo ang isang tao ng mga pangunahing pagpapahalaga at kaugalian.\n\nMga Uri ng Pamilya:\n• Nuclear family — ama, ina, at mga anak\n• Extended family — kasama ang lolo, lola, tito, tita\n• Single-parent family — isang magulang lamang\n• Blended family — pamilyang pinagsama\n\nSa Pilipinas, malapit ang relasyon ng pamilya at itinuturing na importante ang respeto sa mga nakatatanda.'),
      ]),
  ]),
  Subject(icon: '🎵', name: 'MAPEH', color: kTeal, lessons: [
    Lesson(title: 'Arts: Elements and Principles', duration: '30 min', description: 'Identify the elements and principles of art.',
      objectives: ['Name elements of art', 'Apply principles of design', 'Analyze artworks'],
      sections: [
        LessonSection(heading: 'Elements of Art', content: 'The building blocks of all visual art:\n\n• Line — the path of a moving point (straight, curved, zigzag)\n• Shape — 2D enclosed area (circle, square, triangle)\n• Form — 3D object (sphere, cube, cylinder)\n• Color — hue, value, and intensity\n• Value — lightness and darkness\n• Texture — surface quality (rough, smooth, soft)\n• Space — positive (objects) and negative (empty) areas'),
        LessonSection(heading: 'Principles of Design', content: 'How artists organize the elements:\n\n• Balance — equal visual weight (symmetrical or asymmetrical)\n• Emphasis — making one area stand out\n• Movement — leading the eye through the artwork\n• Pattern — repeated elements\n• Rhythm — regular repetition creating visual beat\n• Unity — all parts working together harmoniously\n• Proportion — size relationship between elements'),
      ]),
  ]),
  Subject(icon: '🔧', name: 'TLE', color: kOrange, lessons: [
    Lesson(title: 'Food and Nutrition', duration: '30 min', description: 'Basic nutrition and food preparation skills.',
      objectives: ['Identify food groups', 'Plan a balanced meal', 'Practice basic cooking safety'],
      sections: [
        LessonSection(heading: 'The Food Pyramid', content: 'The Philippine Food Pyramid (Pinggang Pinoy) shows what to eat daily:\n\n• Rice, bread, corn (3-4 cups) — energy foods\n• Vegetables (3 cups) — vitamins and minerals\n• Fruits (2-3 pieces) — vitamins and fiber\n• Fish, meat, poultry (5-6 oz) — body-building foods\n• Dairy (1-2 cups) — calcium for strong bones\n• Fats and oils (use sparingly)\n\nDrink 8 glasses of water every day!'),
      ]),
  ]),
];

final List<Subject> jhGrade9 = [
  Subject(icon: '📐', name: 'Mathematics', color: kAccent, lessons: [
    Lesson(title: 'Quadratic Equations', duration: '40 min', description: 'Solve quadratic equations using various methods.',
      objectives: ['Factor quadratic expressions', 'Use the quadratic formula', 'Solve word problems'],
      sections: [
        LessonSection(heading: 'What is a Quadratic Equation?', content: 'A quadratic equation: ax² + bx + c = 0 (where a ≠ 0)\n\nMethods of solving:\n1. Factoring — rewrite as product of two binomials\n   x² - 5x + 6 = (x-2)(x-3) = 0\n   x = 2 or x = 3\n\n2. Quadratic Formula:\n   x = (-b ± √(b²-4ac)) / 2a\n\n3. Completing the Square\n4. Extracting Square Roots'),
        LessonSection(heading: 'The Quadratic Formula', content: 'For ax² + bx + c = 0:\nx = (-b ± √(b²-4ac)) / 2a\n\nExample: x² - 5x + 6 = 0\na=1, b=-5, c=6\nx = (5 ± √(25-24)) / 2\nx = (5 ± 1) / 2\nx = 3 or x = 2\n\nThe DISCRIMINANT (b²-4ac) tells us:\n• > 0: two real roots\n• = 0: one repeated root\n• < 0: no real roots'),
      ]),
  ]),
  Subject(icon: '🔬', name: 'Science', color: kBlue, lessons: [
    Lesson(title: 'Living Things: Genetics and Heredity', duration: '40 min', description: 'Understand how traits are passed from parents to offspring.',
      objectives: ['Describe DNA and genes', 'Use Punnett squares', 'Distinguish dominant from recessive traits'],
      sections: [
        LessonSection(heading: 'DNA and Genes', content: 'DNA (Deoxyribonucleic Acid) is the blueprint of life.\n\n• Found in the nucleus of every cell\n• Shaped like a double helix (twisted ladder)\n• Made of 4 bases: A, T, G, C (A pairs with T, G pairs with C)\n• Genes are segments of DNA that code for traits\n• Chromosomes are structures that carry genes\n• Humans have 46 chromosomes (23 pairs)'),
        LessonSection(heading: 'Punnett Squares', content: 'A Punnett square predicts the probability of offspring traits.\n\nDominant alleles (B) mask recessive alleles (b)\n• BB = homozygous dominant (brown eyes)\n• Bb = heterozygous (brown eyes — dominant shows)\n• bb = homozygous recessive (blue eyes)\n\nCross of two Bb parents:\n    B    b\nB  BB   Bb\nb  Bb   bb\n\nRatio: 3 brown : 1 blue (75% : 25%)'),
      ]),
  ]),
  Subject(icon: '📖', name: 'English', color: kGreen, lessons: [
    Lesson(title: 'Business and Practical Writing', duration: '35 min', description: 'Write formal letters, emails and reports for practical purposes.',
      objectives: ['Write a formal letter', 'Compose a professional email', 'Format a simple report'],
      sections: [
        LessonSection(heading: 'Formal Letter Format', content: 'A formal letter has these parts:\n\n1. Return Address (your address)\n2. Date\n3. Inside Address (recipient\'s address)\n4. Salutation: "Dear Mr./Ms. [Last Name]:"\n5. Body (3+ paragraphs)\n   - Introduction: state your purpose\n   - Body: provide details\n   - Conclusion: state what you want\n6. Closing: "Sincerely," or "Respectfully,"\n7. Signature\n8. Printed Name\n\nAlways use formal language — no contractions, no slang.'),
      ]),
  ]),
  Subject(icon: '🇵🇭', name: 'Filipino', color: kRed, lessons: [
    Lesson(title: 'Retorika at Wika', duration: '30 min', description: 'Pag-aaral ng mga retorikong pamamaraan sa pagsasalita at pagsulat.',
      objectives: ['Tukuyin ang mga retorikong pamamaraan', 'Gumawa ng mapanghikayat na talumpati', 'Suriin ang mga teksto'],
      sections: [
        LessonSection(heading: 'Ano ang Retorika?', content: 'Ang retorika ay ang sining ng epektibong komunikasyon — pagsasalita o pagsulat upang makuha ang nais mong resulta.\n\nTatlong elemento ng retorika (ayon kay Aristotle):\n• Ethos — kredibilidad ng nagsasalita\n• Pathos — emosyonal na apela sa tagapakinig\n• Logos — lohikal na argumento batay sa katibayan\n\nGinagamit natin ang retorika sa debate, talumpati, at kahit sa simpleng pakikipag-usap.'),
      ]),
  ]),
  Subject(icon: '🌍', name: 'Araling Panlipunan', color: kBrown, lessons: [
    Lesson(title: 'Ekonomiya at Pamumuhay', duration: '35 min', description: 'Pag-aaral ng mga pangunahing konsepto ng ekonomiya at kanilang epekto sa pang-araw-araw na buhay.',
      objectives: ['Ipaliwanag ang basic na konsepto ng ekonomiya', 'Tukuyin ang supply at demand', 'Ilarawan ang papel ng pamahalaan'],
      sections: [
        LessonSection(heading: 'Mga Pangunahing Konsepto ng Ekonomiya', content: 'Ang ekonomiya ay pag-aaral kung paano ginagamit ng mga tao ang limitadong likas-yaman para matugunan ang kanilang mga pangangailangan at kagustuhan.\n\nMga pangunahing konsepto:\n• Scarcity — kakulangan ng likas-yaman\n• Opportunity Cost — ang iniwan mo para sa napili mo\n• Supply — dami ng produktong available\n• Demand — kagustuhan ng mga mamimili\n• Market — lugar ng pagbibili at pagbenta'),
      ]),
  ]),
  Subject(icon: '🙏', name: 'ESP', color: kPurple, lessons: [
    Lesson(title: 'Kalikasan at Kapaligiran', duration: '25 min', description: 'Responsibilidad ng tao sa pangangalaga ng kalikasan.',
      objectives: ['Ilarawan ang relasyon ng tao at kalikasan', 'Tukuyin ang mga environmental issues', 'Magpakita ng mabuting pag-uugali'],
      sections: [
        LessonSection(heading: 'Stewardship ng Kalikasan', content: 'Bilang mga Pilipino, may responsibilidad tayo sa pangangalaga ng ating kalikasan.\n\nMga paraan ng pangangalaga:\n• Recycling at proper waste disposal\n• Pagtatanim ng puno\n• Pagtitipid ng kuryente at tubig\n• Paggamit ng eco-friendly na produkto\n• Pagsali sa environmental advocacy\n\nAng Pilipinas ay isa sa mga "megadiverse" na bansa — tahanan ng libu-libong uri ng halaman at hayop na hindi makikita kahit saan pa sa mundo.'),
      ]),
  ]),
  Subject(icon: '🎵', name: 'MAPEH', color: kTeal, lessons: [
    Lesson(title: 'Health: Adolescent Health', duration: '30 min', description: 'Understanding physical and mental health during adolescence.',
      objectives: ['Describe changes during puberty', 'Identify healthy habits', 'Understand mental health basics'],
      sections: [
        LessonSection(heading: 'Adolescence and Puberty', content: 'Adolescence is the transition from childhood to adulthood (ages 10-19).\n\nPhysical changes during puberty:\nFor boys: voice deepens, body hair grows, muscles develop\nFor girls: menstruation begins, hips widen, breasts develop\nFor both: growth spurt, skin changes (acne), emotional changes\n\nThese changes are NORMAL and part of growing up. If you have questions, talk to a trusted adult, school nurse, or doctor.'),
        LessonSection(heading: 'Mental Health for Teens', content: 'Mental health is just as important as physical health.\n\nSigns you may need support:\n• Feeling sad or hopeless for a long time\n• Withdrawing from friends and family\n• Loss of interest in activities you used to enjoy\n• Difficulty concentrating in school\n• Changes in sleep or appetite\n\nWhat to do:\n✓ Talk to someone you trust\n✓ Exercise regularly\n✓ Get enough sleep (8-10 hours)\n✓ Limit social media time\n✓ Practice deep breathing or meditation'),
      ]),
  ]),
  Subject(icon: '🔧', name: 'TLE', color: kOrange, lessons: [
    Lesson(title: 'Entrepreneurship Basics', duration: '30 min', description: 'Introduction to entrepreneurship and small business management.',
      objectives: ['Define entrepreneurship', 'Identify business opportunities', 'Create a simple business plan'],
      sections: [
        LessonSection(heading: 'What is Entrepreneurship?', content: 'An entrepreneur is someone who creates and manages a business, taking risks for profit.\n\nQualities of a good entrepreneur:\n• Creative and innovative\n• Risk-taker (calculated risks)\n• Persistent and hardworking\n• Good communicator\n• Problem-solver\n\nFamous Filipino entrepreneurs:\n• Henry Sy — SM Group (started with a shoe store)\n• John Gokongwei — JG Summit Holdings\n• Socorro Ramos — National Book Store'),
        LessonSection(heading: 'SWOT Analysis', content: 'SWOT helps analyze a business idea:\n\nStrengths — what you do well\nWeaknesses — areas to improve\nOpportunities — external factors that help\nThreats — external factors that hurt\n\nExample for a school canteen business:\nS: Good location, affordable prices\nW: Limited capital, small space\nO: Growing student population\nT: Other food vendors nearby'),
      ]),
  ]),
];

final List<Subject> jhGrade10 = [
  Subject(icon: '📐', name: 'Mathematics', color: kAccent, lessons: [
    Lesson(title: 'Sequences and Series', duration: '40 min', description: 'Arithmetic and geometric sequences and their applications.',
      objectives: ['Find terms of sequences', 'Calculate sums of series', 'Apply to real-world problems'],
      sections: [
        LessonSection(heading: 'Arithmetic Sequences', content: 'An arithmetic sequence has a constant difference (d) between terms.\n\nFormula for nth term: an = a1 + (n-1)d\n\nExample: 3, 7, 11, 15... (d = 4)\na1 = 3, d = 4\na10 = 3 + (10-1)(4) = 3 + 36 = 39\n\nSum of n terms: Sn = n/2 × (a1 + an)\nS10 = 10/2 × (3 + 39) = 5 × 42 = 210'),
        LessonSection(heading: 'Geometric Sequences', content: 'A geometric sequence has a constant ratio (r) between terms.\n\nFormula for nth term: an = a1 × r^(n-1)\n\nExample: 2, 6, 18, 54... (r = 3)\na1 = 2, r = 3\na5 = 2 × 3^4 = 2 × 81 = 162\n\nSum formula: Sn = a1(1 - r^n) / (1 - r), r ≠ 1'),
      ]),
  ]),
  Subject(icon: '🔬', name: 'Science', color: kBlue, lessons: [
    Lesson(title: 'Plate Tectonics and Earthquakes', duration: '35 min', description: 'Understand Earth\'s structure and the causes of earthquakes and volcanoes.',
      objectives: ['Describe Earth\'s layers', 'Explain plate tectonics', 'Understand why Philippines has earthquakes'],
      sections: [
        LessonSection(heading: 'Structure of the Earth', content: 'The Earth has four main layers:\n\n1. Inner Core — solid iron and nickel, ~5,000°C\n2. Outer Core — liquid iron and nickel\n3. Mantle — semi-solid rock, largest layer\n4. Crust — thin outermost layer where we live\n   • Continental crust (under land)\n   • Oceanic crust (under oceans)\n\nThe lithosphere (crust + upper mantle) is broken into large pieces called tectonic plates.'),
        LessonSection(heading: 'Why the Philippines has Many Earthquakes', content: 'The Philippines sits on the "Pacific Ring of Fire" — a zone of intense volcanic and earthquake activity.\n\nOur location:\n• Philippine Plate meets the Eurasian Plate\n• Pacific Plate subducts under the Philippine Plate\n• This creates the Philippine Trench (second deepest in the world)\n\nSubduction — when one plate goes under another — causes:\n• Earthquakes\n• Tsunamis\n• Volcanic eruptions\n\nFamous Philippine earthquakes: 1990 Luzon quake (7.8 magnitude), 2013 Bohol quake'),
      ]),
  ]),
  Subject(icon: '📖', name: 'English', color: kGreen, lessons: [
    Lesson(title: 'Research Writing', duration: '45 min', description: 'How to plan, research and write an academic research paper.',
      objectives: ['Choose and narrow a topic', 'Evaluate sources', 'Write with citations'],
      sections: [
        LessonSection(heading: 'Steps in Research Writing', content: '1. Choose a topic — something you are curious about\n2. Narrow your topic — from broad to specific\n   Too broad: Climate Change\n   Better: Effects of Climate Change on Philippine Rice Production\n\n3. Create a research question\n4. Find and evaluate sources (books, journals, reliable websites)\n5. Take notes and organize information\n6. Write a thesis statement\n7. Create an outline\n8. Write the first draft\n9. Revise and edit\n10. Add citations and bibliography'),
      ]),
  ]),
  Subject(icon: '🇵🇭', name: 'Filipino', color: kRed, lessons: [
    Lesson(title: 'Akdang Pampaaralan at Panlipunan', duration: '30 min', description: 'Pagsulat ng mga akdang may kaugnayan sa paaralan at lipunan.',
      objectives: ['Sumulat ng editoryal', 'Gumawa ng research paper sa Filipino', 'Paunlarin ang kritikal na pag-iisip'],
      sections: [
        LessonSection(heading: 'Pagsulat ng Editoryal', content: 'Ang editoryal ay isang sanaysay na nagpapahayag ng opinyon tungkol sa isang isyung panlipunan.\n\nMga bahagi ng editoryal:\n1. Pamagat — nakakaakit at nagsasaad ng paksa\n2. Introduksyon — nagpapakilala ng isyu\n3. Katawan — nagbibigay ng argumento at ebidensya\n4. Konklusyon — nagbubuod at nagbibigay ng rekomendasyon\n\nMga halimbawa ng paksa:\n• Kabataan at social media\n• Kalikasan at kapaligiran\n• Edukasyon sa panahon ng pandemya'),
      ]),
  ]),
  Subject(icon: '🌍', name: 'Araling Panlipunan', color: kBrown, lessons: [
    Lesson(title: 'Kontemporaryong Isyu sa Pilipinas', duration: '35 min', description: 'Pag-aaral ng mga kasalukuyang isyu sa Pilipinas at kanilang solusyon.',
      objectives: ['Tukuyin ang mga isyung panlipunan', 'Suriin ang mga sanhi at epekto', 'Magmungkahi ng mga solusyon'],
      sections: [
        LessonSection(heading: 'Mga Isyung Kinakaharap ng Pilipinas', content: 'Ang Pilipinas ay kinakaharap ng maraming hamon:\n\n1. Kahirapan — maraming Pilipino ang nabubuhay sa kahirapan\n2. Korupsyon — pag-abuso sa kapangyarihan at pampublikong pondo\n3. Kakulangan sa edukasyon — hindi lahat ay may access sa kalidad na edukasyon\n4. Climate Change — ang Pilipinas ay isa sa mga pinaka-vulnerable sa climate change\n5. Karahasan — peace and order issues\n\nBilang kabataan, mayroon kang papel sa pagbabago ng lipunan.'),
      ]),
  ]),
  Subject(icon: '🙏', name: 'ESP', color: kPurple, lessons: [
    Lesson(title: 'Pagkamamamayan at Demokrasya', duration: '25 min', description: 'Mga karapatan at responsibilidad ng isang mamamayan sa demokratikong lipunan.',
      objectives: ['Ilarawan ang demokratikong lipunan', 'Tukuyin ang mga karapatan ng mamamayan', 'Ipakita ang aktibong pagkamamamayan'],
      sections: [
        LessonSection(heading: 'Demokrasya at Pagkamamamayan', content: 'Ang demokrasya ay isang sistema ng pamahalaan kung saan ang kapangyarihan ay nagmumula sa mamamayan.\n\nSa isang demokratikong bansa:\n• Ang bawat mamamayan ay may karapatan na bumoto\n• Protektado ang kalayaan ng salita at ng pamamahayag\n• May karapatang magtipon at mag-organisa\n• Pantay-pantay ang lahat sa harap ng batas\n\nBilang kabataan ng Pilipinas, maaari kang lumahok sa prosesong demokratiko sa pamamagitan ng:\n• Pagboto pagdating ng tamang edad\n• Pagiging kasapi ng youth organizations\n• Paglahok sa community service'),
      ]),
  ]),
  Subject(icon: '🎵', name: 'MAPEH', color: kTeal, lessons: [
    Lesson(title: 'PE: Sports and Fitness', duration: '30 min', description: 'Team sports strategies and advanced fitness concepts.',
      objectives: ['Apply sports strategies', 'Understand fitness principles', 'Plan a personal fitness program'],
      sections: [
        LessonSection(heading: 'FITT Principle', content: 'The FITT principle guides how to plan exercise:\n\nF — Frequency: How often? (3-5 days per week)\nI — Intensity: How hard? (moderate to vigorous)\nT — Time: How long? (30-60 minutes)\nT — Type: What kind? (aerobic, strength, flexibility)\n\nProgressive Overload:\nGradually increase frequency, intensity, or time to continue improving. Your body adapts — you must challenge it more over time.'),
      ]),
  ]),
  Subject(icon: '🔧', name: 'TLE', color: kOrange, lessons: [
    Lesson(title: 'Advanced ICT Skills', duration: '35 min', description: 'Advanced computer skills including basic programming and digital design.',
      objectives: ['Use advanced spreadsheet functions', 'Create simple programs', 'Design basic graphics'],
      sections: [
        LessonSection(heading: 'Advanced Excel/Spreadsheet Skills', content: 'Beyond basic formulas:\n\nIF function:\n=IF(A1>=75, "PASSED", "FAILED")\n\nVLOOKUP:\n=VLOOKUP(lookup_value, table_array, col_index, FALSE)\nUsed to search for a value in a table.\n\nPivotTable:\n• Summarize large amounts of data\n• Create automatic totals and averages\n• Generate charts from data\n\nConditional Formatting:\n• Highlight cells based on values\n• Color-code grades automatically'),
        LessonSection(heading: 'Introduction to Programming', content: 'Programming is giving instructions to a computer.\n\nBasic Python:\nname = "Juan"\nprint("Hello, " + name)\n\nIf statement:\ngrade = 85\nif grade >= 75:\n    print("Passed!")\nelse:\n    print("Need to study more.")\n\nLoop:\nfor i in range(1, 6):\n    print(i)  # prints 1 to 5\n\nPython is free, easy to learn, and used in AI and data science!'),
      ]),
  ]),
];

final Map<String, List<Subject>> juniorHighSubjects = {
  'Grade 7':  jhGrade7,
  'Grade 8':  jhGrade8,
  'Grade 9':  jhGrade9,
  'Grade 10': jhGrade10,
};

// ─── SENIOR HIGH / TRACK SUBJECTS ────────────────────────────────────────────
final Map<String, List<Subject>> trackSubjects = {
  'ALS Track': [
    Subject(icon: '📐', name: 'Mathematics', color: kAccent, lessons: [
      Lesson(title: 'Whole Numbers & Operations', duration: '30 min', description: 'Master addition, subtraction, multiplication and division.',
        objectives: ['Perform basic arithmetic operations', 'Solve word problems', 'Apply PEMDAS/BODMAS'],
        sections: [
          LessonSection(heading: 'What are Whole Numbers?', content: 'Whole numbers are numbers without fractions or decimals: 0, 1, 2, 3...\n\nExample: 5 mangoes + 3 mangoes = 8 mangoes.'),
          LessonSection(heading: 'Order of Operations (PEMDAS)', content: '1. Parentheses\n2. Exponents\n3. Multiplication & Division\n4. Addition & Subtraction\n\nExample: 2 + 3 × 4 = 14 (NOT 20)'),
        ]),
      Lesson(title: 'Fractions & Decimals', duration: '35 min', description: 'Understand fractions and decimals.',
        objectives: ['Add and subtract fractions', 'Convert fractions to decimals'],
        sections: [
          LessonSection(heading: 'Understanding Fractions', content: 'A fraction represents a part of a whole.\n• Numerator (top) — parts you have\n• Denominator (bottom) — total parts\n\nExample: 3/8 of a pizza'),
          LessonSection(heading: 'Converting Fractions to Decimals', content: 'Divide numerator by denominator:\n1/2 = 0.5\n1/4 = 0.25\n3/4 = 0.75'),
        ]),
    ]),
    Subject(icon: '🔬', name: 'Science', color: kBlue, lessons: [
      Lesson(title: 'The Scientific Method', duration: '25 min', description: 'How scientists solve problems.',
        objectives: ['Identify steps of the scientific method', 'Formulate a hypothesis'],
        sections: [
          LessonSection(heading: 'Steps of the Scientific Method', content: '1. Observation\n2. Question\n3. Hypothesis\n4. Experiment\n5. Data Collection\n6. Conclusion'),
          LessonSection(heading: 'Forming a Hypothesis', content: 'Format: "If [cause], then [effect] because [reason]."\n\nExample: "If a plant gets more sunlight, then it will grow taller."'),
        ]),
      Lesson(title: 'Cells — Building Blocks of Life', duration: '35 min', description: 'Structure and function of cells.',
        objectives: ['Identify cell parts', 'Compare plant vs animal cells'],
        sections: [
          LessonSection(heading: 'Key Cell Organelles', content: '• Nucleus — brain of the cell\n• Mitochondria — powerhouse\n• Cell Membrane — controls entry/exit\n• Ribosomes — make proteins\n• Vacuole — stores water'),
        ]),
    ]),
    Subject(icon: '📖', name: 'English', color: kGreen, lessons: [
      Lesson(title: 'Parts of Speech', duration: '30 min', description: 'Master the 8 parts of speech.',
        objectives: ['Identify nouns, verbs, adjectives', 'Use pronouns correctly'],
        sections: [
          LessonSection(heading: 'Nouns and Verbs', content: 'Noun: person, place, thing, or idea\nExamples: student, Manila, book\n\nVerb: action or state of being\nExamples: run, eat, is, are'),
          LessonSection(heading: 'Adjectives & Adverbs', content: 'Adjectives describe nouns: "The tall student"\nAdverbs describe verbs: "She runs quickly"'),
        ]),
    ]),
    Subject(icon: '🌍', name: 'Araling Panlipunan', color: kBrown, lessons: [
      Lesson(title: 'Kasaysayan ng Pilipinas', duration: '35 min', description: 'Mga pangunahing pangyayari sa kasaysayan ng Pilipinas.',
        objectives: ['Tukuyin ang mga panahon ng kasaysayan', 'Kilalanin ang mga bayani'],
        sections: [
          LessonSection(heading: 'Mga Bayaning Pilipino', content: 'Dr. Jose Rizal — Pambansang bayani, sumulat ng Noli Me Tangere\nAndres Bonifacio — Itinatag ang Katipunan noong 1892'),
        ]),
    ]),
  ],
  'STEM Track': [
    Subject(icon: '🧮', name: 'Advanced Math', color: kAccent, lessons: [
      Lesson(title: 'Quadratic Equations', duration: '45 min', description: 'Solve using factoring and quadratic formula.',
        objectives: ['Factor quadratic expressions', 'Use the quadratic formula', 'Graph parabolas'],
        sections: [
          LessonSection(heading: 'The Quadratic Formula', content: 'For ax² + bx + c = 0:\nx = (-b ± √(b²-4ac)) / 2a\n\nExample: x² - 5x + 6 = 0\nx = 3 or x = 2'),
          LessonSection(heading: 'The Discriminant', content: 'b² - 4ac tells us:\n• > 0: two real roots\n• = 0: one repeated root\n• < 0: no real roots'),
        ]),
      Lesson(title: 'Trigonometry', duration: '50 min', description: 'Trig ratios and solving triangles.',
        objectives: ['Define sin, cos, tan', 'Apply SOH-CAH-TOA', 'Solve right triangles'],
        sections: [
          LessonSection(heading: 'SOH-CAH-TOA', content: 'sin θ = Opposite / Hypotenuse\ncos θ = Adjacent / Hypotenuse\ntan θ = Opposite / Adjacent'),
        ]),
    ]),
    Subject(icon: '⚗️', name: 'Chemistry', color: kTeal, lessons: [
      Lesson(title: 'Atomic Structure', duration: '40 min', description: 'Structure of atoms and electron configuration.',
        objectives: ['Describe atomic structure', 'Write electron configurations'],
        sections: [
          LessonSection(heading: 'Parts of an Atom', content: '• Protons (+) — in nucleus, determine element\n• Neutrons (neutral) — in nucleus, add mass\n• Electrons (-) — orbit nucleus in shells'),
          LessonSection(heading: 'Electron Configuration', content: 'Electrons fill: 1s, 2s, 2p, 3s, 3p...\n\nCarbon (6): 1s² 2s² 2p²\n4 valence electrons → forms 4 bonds'),
        ]),
    ]),
    Subject(icon: '💻', name: 'Computer Science', color: kIndigo, lessons: [
      Lesson(title: 'Introduction to Programming', duration: '45 min', description: 'Programming fundamentals and Python basics.',
        objectives: ['Understand algorithms', 'Write basic Python code', 'Use loops and conditionals'],
        sections: [
          LessonSection(heading: 'Basic Python', content: 'Variables:\nname = "Juan"\nage = 16\nprint("Hello, " + name)\n\nIf statement:\nif age >= 18:\n    print("Adult")\nelse:\n    print("Minor")\n\nLoop:\nfor i in range(5):\n    print(i)'),
        ]),
    ]),
    Subject(icon: '🧬', name: 'Biology', color: kGreen, lessons: [
      Lesson(title: 'Genetics & DNA', duration: '45 min', description: 'Heredity, DNA and traits.',
        objectives: ['Describe DNA structure', 'Explain Mendelian genetics', 'Solve genetics problems'],
        sections: [
          LessonSection(heading: 'DNA Structure', content: 'Double helix shape\n4 bases: A-T, G-C pairing\nFound in nucleus of every cell\nGenes are segments of DNA that code for traits'),
          LessonSection(heading: 'Punnett Square', content: 'Cross Bb × Bb:\n    B    b\nB  BB   Bb\nb  Bb   bb\nRatio: 3 brown : 1 blue'),
        ]),
    ]),
  ],
  'TESDA Track': [
    Subject(icon: '💻', name: 'ICT Fundamentals', color: kIndigo, lessons: [
      Lesson(title: 'Computer Hardware & Software', duration: '35 min', description: 'Computer components and operating systems.',
        objectives: ['Identify hardware components', 'Distinguish hardware from software', 'Navigate an OS'],
        sections: [
          LessonSection(heading: 'Computer Hardware', content: 'Input: Keyboard, Mouse, Scanner\nOutput: Monitor, Printer, Speakers\nStorage: HDD/SSD, USB, RAM'),
          LessonSection(heading: 'Microsoft Office Essentials', content: 'Word shortcuts:\nCtrl+B = Bold\nCtrl+S = Save\nCtrl+Z = Undo\n\nExcel formulas:\n=SUM(A1:A10)\n=AVERAGE(B1:B5)\n=IF(A1>75,"Pass","Fail")'),
        ]),
    ]),
    Subject(icon: '🍳', name: 'Food & Beverage', color: kAccent, lessons: [
      Lesson(title: 'Food Safety & Hygiene', duration: '30 min', description: 'Food safety standards in kitchen.',
        objectives: ['Apply food safety standards', 'Practice personal hygiene', 'Prevent cross-contamination'],
        sections: [
          LessonSection(heading: 'Temperature Danger Zone', content: '5°C to 60°C — bacteria grow rapidly here\n\nSafe temps:\n• Refrigerator: 0-4°C\n• Freezer: -18°C or below\n• Hot food: 60°C+\n• Poultry: 74°C internal'),
        ]),
    ]),
    Subject(icon: '🔧', name: 'Electrical Installation', color: kBrown, lessons: [
      Lesson(title: 'Electrical Safety', duration: '35 min', description: 'Safety practices for electrical work.',
        objectives: ['Identify hazards', 'Use PPE', 'Apply lockout/tagout'],
        sections: [
          LessonSection(heading: 'PPE for Electrical Work', content: '• Insulated gloves\n• Safety glasses\n• Hard hat\n• Insulated tools (1000V rated)\n• Rubber-soled shoes\n\nAlways lockout/tagout before working on circuits!'),
        ]),
    ]),
    Subject(icon: '✂️', name: 'Dressmaking', color: kPink, lessons: [
      Lesson(title: 'Basic Sewing Techniques', duration: '40 min', description: 'Sewing machine use and basic stitches.',
        objectives: ['Thread a sewing machine', 'Sew basic stitches', 'Read a pattern'],
        sections: [
          LessonSection(heading: 'Basic Stitches', content: '1. Straight Stitch — joins fabrics\n2. Zigzag — prevents fraying\n3. Back Stitch — strongest hand stitch\n4. Basting — temporary long stitches\n\nStandard seam allowance: 1.5 cm'),
        ]),
    ]),
  ],
};

// ─── API SERVICE ──────────────────────────────────────────────────────────────
class ApiService {
  static const String baseUrl = 'http://localhost:8000';
  static String? _token;
  static String? _grade;
  static String? _track;

  static Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    _grade = prefs.getString('grade');
    _track = prefs.getString('track');
  }

  static Future<void> saveToken(String token, String grade, String track) async {
    _token = token; _grade = grade; _track = track;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
    await prefs.setString('grade', grade);
    await prefs.setString('track', track);
  }

  static Future<void> clearToken() async {
    _token = null; _grade = null; _track = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('grade');
    await prefs.remove('track');
  }

  static bool get isLoggedIn => _token != null;
  static String get grade => _grade ?? 'Grade 7';
  static String get track => _track ?? 'Junior High School';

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
    } catch (e) { throw Exception(e.toString().replaceAll('Exception: ', '')); }
  }

  static Future<Map<String, dynamic>> get(String path) async {
    try {
      final res = await http.get(Uri.parse('$baseUrl$path'), headers: headers);
      final data = jsonDecode(res.body);
      if (res.statusCode >= 400) throw Exception(data['detail'] ?? 'Error');
      return data;
    } catch (e) { throw Exception(e.toString().replaceAll('Exception: ', '')); }
  }
}

// ─── APP ──────────────────────────────────────────────────────────────────────
class FronesisApp extends StatelessWidget {
  const FronesisApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'FRONESIS AI', debugShowCheckedModeBanner: false,
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: kAccent), useMaterial3: true),
    home: const SplashScreen(),
  );
}

// ─── SPLASH ───────────────────────────────────────────────────────────────────
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() { super.initState(); _check(); }
  Future<void> _check() async {
    await ApiService.loadToken();
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(
      builder: (_) => ApiService.isLoggedIn ? const MainShell() : const LoginScreen()));
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: kPrimary,
    body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(width: 90, height: 90, decoration: BoxDecoration(color: kAccent, borderRadius: BorderRadius.circular(22)),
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

// ─── LOGIN ────────────────────────────────────────────────────────────────────
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _e = TextEditingController(), _p = TextEditingController();
  bool _loading = false; String? _error;

  Future<void> _login() async {
    setState(() { _loading = true; _error = null; });
    try {
      final res = await ApiService.post('/auth/login', {'email': _e.text.trim(), 'password': _p.text});
      final grade = res['user']['grade'] ?? 'Grade 7';
      final track = res['user']['track'] ?? getDefaultTrack(grade);
      await ApiService.saveToken(res['token'], grade, track);
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainShell()));
    } catch (e) { setState(() { _error = e.toString().replaceAll('Exception: ', ''); }); }
    finally { setState(() { _loading = false; }); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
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
  @override State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _n = TextEditingController(), _e = TextEditingController(), _p = TextEditingController();
  String _grade = 'Grade 7';
  String _track = 'Junior High School';
  bool _loading = false; String? _error;

  final List<String> _grades = ['Grade 7','Grade 8','Grade 9','Grade 10','Grade 11','Grade 12'];

  void _onGradeChanged(String? v) {
    if (v == null) return;
    setState(() {
      _grade = v;
      _track = getDefaultTrack(v);
    });
  }

  Future<void> _register() async {
    setState(() { _loading = true; _error = null; });
    try {
      final res = await ApiService.post('/auth/register', {
        'name': _n.text.trim(), 'email': _e.text.trim(),
        'password': _p.text, 'grade': _grade, 'track': _track,
      });
      await ApiService.saveToken(res['token'], _grade, _track);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const MainShell()), (_) => false);
    } catch (e) { setState(() { _error = e.toString().replaceAll('Exception: ', ''); }); }
    finally { setState(() { _loading = false; }); }
  }

  @override
  Widget build(BuildContext context) {
    final isJH = isJuniorHigh(_grade);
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
        _drop(_grade, _grades, _onGradeChanged),
        const SizedBox(height: 14),

        // Show track selector ONLY for Grade 11 & 12
        if (!isJH) ...[
          _lbl('Learning Track'), const SizedBox(height: 6),
          _drop(_track, ['ALS Track','STEM Track','TESDA Track'], (v) => setState(() => _track = v!)),
          const SizedBox(height: 14),
        ],

        // Show grade info badge for Junior High
        if (isJH) ...[
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(10)),
              child: Row(children: [
                const Icon(Icons.info_outline, color: Colors.white60, size: 16),
                const SizedBox(width: 8),
                Expanded(child: Text('Grade 7-10 follows the K-12 Junior High School curriculum with 8 core subjects.',
                    style: const TextStyle(color: Colors.white60, fontSize: 12))),
              ])),
          const SizedBox(height: 14),
        ],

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
      value: val, onChanged: fn, dropdownColor: const Color(0xFF3A2060),
      style: const TextStyle(color: Colors.white, fontSize: 14),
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
  @override State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _idx = 0;
  final _screens = const [HomeScreen(), ModuleScreen(), AITutorScreen(), ProfileScreen()];
  @override
  Widget build(BuildContext context) => Scaffold(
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

// ─── HOME SCREEN ──────────────────────────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, dynamic>? _progress, _user;
  bool _loading = true;

  @override void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final p = await ApiService.get('/progress');
      final u = await ApiService.get('/auth/me');
      setState(() { _progress = p; _user = u; _loading = false; });
    } catch (_) { setState(() => _loading = false); }
  }

  String get _grade => _user?['grade'] ?? ApiService.grade;
  String get _track => _user?['track'] ?? ApiService.track;
  List<Subject> get _subjects => getSubjectsForGrade(_grade, _track);

  double _prog(String subject) {
    if (_progress == null) return 0;
    final list = _progress!['subjects'] as List? ?? [];
    final m = list.where((s) => s['subject'] == subject);
    if (m.isEmpty) return 0;
    return ((m.first['modules_done'] ?? 0) as int) / (m.first['total_modules'] ?? 8);
  }

  @override
  Widget build(BuildContext context) {
    final name = _user?['name'] ?? 'Student';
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
                // Header
                Container(color: kPrimary, padding: const EdgeInsets.fromLTRB(20,20,20,20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('FRONESIS AI', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                      Text('Good day, $name!', style: const TextStyle(color: Colors.white70, fontSize: 14)),
                      const SizedBox(height: 4),
                      Row(children: [
                        _badge(_grade, kAccent.withOpacity(0.4)),
                        const SizedBox(width: 6),
                        _badge(isJuniorHigh(_grade) ? 'Junior High' : _track, kGreen.withOpacity(0.4)),
                      ]),
                    ])),
                    CircleAvatar(radius: 24, backgroundColor: kAccent,
                        child: Text(name.isNotEmpty ? name[0].toUpperCase() : 'S',
                            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700))),
                  ]),
                  const SizedBox(height: 16),
                  Row(children: [
                    _headerStat(Icons.book_outlined, '$totalDone', 'Modules Done'),
                    const SizedBox(width: 10),
                    _headerStat(Icons.star_outline, '$avgScore%', 'Avg Score'),
                    const SizedBox(width: 10),
                    _headerStat(Icons.local_fire_department_outlined, '$streak', 'Day Streak'),
                  ]),
                ])),

                // Daily quote
                Container(margin: const EdgeInsets.all(16), padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: kPurple.withOpacity(0.3))),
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

                // Quick access
                _secLabel('Quick Access'),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Row(children: [
                  _quickBtn(Icons.chat_bubble_outline, 'AI Tutor', kAccent),
                  const SizedBox(width: 10),
                  _quickBtn(Icons.quiz_outlined, 'Take Quiz', kGreen),
                  const SizedBox(width: 10),
                  _quickBtn(Icons.translate, 'Translate', kBlue),
                  const SizedBox(width: 10),
                  _quickBtn(Icons.bar_chart, 'Progress', kPrimary),
                ])),
                const SizedBox(height: 16),

                // Continue learning
                _secLabel('Continue Learning'),
                SizedBox(height: 130, child: ListView.builder(
                  scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _subjects.length,
                  itemBuilder: (_, i) {
                    final s = _subjects[i];
                    final p = _prog(s.name);
                    return GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SubjectDetailScreen(subject: s))),
                      child: Container(width: 160, margin: const EdgeInsets.only(right: 12), padding: const EdgeInsets.all(14),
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

                // Announcements
                _secLabel('Announcements'),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Column(children: [
                  _annoCard('📢', 'New Modules Available', 'Check out the latest lessons added to your curriculum!', kBlue),
                  const SizedBox(height: 8),
                  _annoCard('🏆', 'Weekly Quiz Challenge', 'Complete all quizzes this week to earn a badge!', kGreen),
                  const SizedBox(height: 8),
                  _annoCard('🎓', 'DepEd Partnership', 'FRONESIS modules are aligned with the K-12 curriculum.', kBrown),
                ])),
                const SizedBox(height: 16),

                // Progress
                Container(margin: const EdgeInsets.symmetric(horizontal: 16), padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: kPurple.withOpacity(0.3), borderRadius: BorderRadius.circular(14)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      _secLabel('Subject Progress'),
                      ..._subjects.map((s) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Row(children: [Text(s.icon, style: const TextStyle(fontSize: 14)), const SizedBox(width: 6),
                            Text(s.name, style: const TextStyle(fontSize: 12, color: kPrimary, fontWeight: FontWeight.w500))]),
                          Text('${(_prog(s.name) * 100).toInt()}%', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: s.color)),
                        ]),
                        const SizedBox(height: 4),
                        ClipRRect(borderRadius: BorderRadius.circular(3), child: LinearProgressIndicator(
                            value: _prog(s.name), backgroundColor: Colors.white54,
                            valueColor: AlwaysStoppedAnimation<Color>(s.color), minHeight: 7)),
                      ]))),
                    ])),
                const SizedBox(height: 24),
              ]),
            ))),
    );
  }

  Widget _badge(String t, Color c) => Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(8)),
      child: Text(t, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)));
  Widget _headerStat(IconData icon, String val, String lbl) => Expanded(child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(10)),
      child: Column(children: [Icon(icon, color: Colors.white70, size: 16), const SizedBox(height: 4),
        Text(val, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
        Text(lbl, style: const TextStyle(color: Colors.white54, fontSize: 9))])));
  Widget _quickBtn(IconData icon, String lbl, Color color) => Expanded(child: GestureDetector(onTap: () {},
      child: Container(padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
          child: Column(children: [Icon(icon, color: Colors.white, size: 18), const SizedBox(height: 4),
            Text(lbl, style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w600))]))));
  Widget _secLabel(String t) => Padding(padding: const EdgeInsets.fromLTRB(16,4,16,10),
      child: Text(t.toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: kPrimary, letterSpacing: 0.7)));
  Widget _annoCard(String emoji, String title, String body, Color color) => Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: color.withOpacity(0.3))),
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
  @override State<ModuleScreen> createState() => _ModuleScreenState();
}

class _ModuleScreenState extends State<ModuleScreen> {
  String _selectedTrack = '';
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _selectedTrack = ApiService.track;
    _initialized = true;
  }

  List<Subject> get _subjects {
    final grade = ApiService.grade;
    if (isJuniorHigh(grade)) return getSubjectsForGrade(grade, 'Junior High School');
    return trackSubjects[_selectedTrack] ?? trackSubjects['ALS Track']!;
  }

  @override
  Widget build(BuildContext context) {
    final grade = ApiService.grade;
    final isJH = isJuniorHigh(grade);
    final tracks = getTracksForGrade(grade);

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(child: Column(children: [
        Container(
          color: kPrimary,
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Learning Modules', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(isJH ? '$grade — K-12 Core Subjects' : 'Choose your track and subject',
                style: const TextStyle(color: Colors.white60, fontSize: 12)),
            if (!isJH) ...[
              const SizedBox(height: 14),
              Row(children: [
                Expanded(child: GestureDetector(
                  onTap: () => setState(() => _selectedTrack = 'ALS Track'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: _selectedTrack == 'ALS Track' ? kAccent : Colors.white12,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('ALS', textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
                            color: _selectedTrack == 'ALS Track' ? Colors.white : Colors.white60)),
                  ),
                )),
                const SizedBox(width: 8),
                Expanded(child: GestureDetector(
                  onTap: () => setState(() => _selectedTrack = 'STEM Track'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: _selectedTrack == 'STEM Track' ? kAccent : Colors.white12,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('STEM', textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
                            color: _selectedTrack == 'STEM Track' ? Colors.white : Colors.white60)),
                  ),
                )),
                const SizedBox(width: 8),
                Expanded(child: GestureDetector(
                  onTap: () => setState(() => _selectedTrack = 'TESDA Track'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: _selectedTrack == 'TESDA Track' ? kAccent : Colors.white12,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('TESDA', textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
                            color: _selectedTrack == 'TESDA Track' ? Colors.white : Colors.white60)),
                  ),
                )),
              ]),
            ],
            if (isJH) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: kAccent.withOpacity(0.3), borderRadius: BorderRadius.circular(8)),
                child: Text('8 Core Subjects for $grade',
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
              ),
            ],
          ]),
        ),
        Expanded(child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _subjects.length,
          itemBuilder: (_, i) {
            final s = _subjects[i];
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
                      Row(children: s.lessons.take(2).map((l) => Container(
                          margin: const EdgeInsets.only(right: 6), padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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

// ─── SUBJECT DETAIL ───────────────────────────────────────────────────────────
class SubjectDetailScreen extends StatelessWidget {
  final Subject subject;
  const SubjectDetailScreen({super.key, required this.subject});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(child: Column(children: [
        Container(color: subject.color, padding: const EdgeInsets.fromLTRB(20,14,20,20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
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
          padding: const EdgeInsets.all(16), itemCount: subject.lessons.length,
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
                        Icon(Icons.access_time, size: 12, color: subject.color), const SizedBox(width: 4),
                        Text(lesson.duration, style: TextStyle(fontSize: 11, color: subject.color, fontWeight: FontWeight.w600)),
                        const SizedBox(width: 12),
                        Icon(Icons.check_circle_outline, size: 12, color: subject.color), const SizedBox(width: 4),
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
  @override State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  final _ctrl = TextEditingController(), _scroll = ScrollController();
  bool _aiLoading = false, _showChat = false;
  final List<Map<String, String>> _msgs = [];

  @override
  void initState() {
    super.initState();
    _msgs.add({'role': 'ai', 'text': 'Hi! I\'m FRONESIS AI. Ask me anything about "${widget.lesson.title}"!'});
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
        Container(color: widget.subject.color, padding: const EdgeInsets.fromLTRB(20,14,20,14),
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
          Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
              border: Border.all(color: widget.subject.color.withOpacity(0.2))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Icon(Icons.access_time, size: 14, color: widget.subject.color), const SizedBox(width: 6),
              Text(widget.lesson.duration, style: TextStyle(fontSize: 12, color: widget.subject.color, fontWeight: FontWeight.w600))]),
            const SizedBox(height: 10),
            const Text('Learning Objectives:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: kPrimary)),
            const SizedBox(height: 6),
            ...widget.lesson.objectives.map((o) => Padding(padding: const EdgeInsets.only(bottom: 4), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.check_circle, size: 14, color: widget.subject.color), const SizedBox(width: 8),
              Expanded(child: Text(o, style: const TextStyle(fontSize: 12, color: Color(0xFF3A2060)))),
            ]))),
          ])),
          const SizedBox(height: 16),
          ...widget.lesson.sections.asMap().entries.map((entry) {
            final idx = entry.key; final sec = entry.value;
            return Container(margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: widget.subject.color.withOpacity(0.15))),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(color: widget.subject.color, borderRadius: const BorderRadius.vertical(top: Radius.circular(11))),
                      child: Row(children: [
                        Container(width: 22, height: 22, decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
                            child: Center(child: Text('${idx + 1}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)))),
                        const SizedBox(width: 10),
                        Expanded(child: Text(sec.heading, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700))),
                      ])),
                  Padding(padding: const EdgeInsets.all(14),
                      child: Text(sec.content, style: const TextStyle(fontSize: 13, color: Color(0xFF3A2060), height: 1.6))),
                ]));
          }),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => setState(() => _showChat = !_showChat),
            child: Container(padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: kPrimary, borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  const Icon(Icons.auto_awesome, color: Colors.white70, size: 16), const SizedBox(width: 10),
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
                      if (i == _msgs.length) return const Padding(padding: EdgeInsets.all(8), child: Row(children: [
                        SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white54)),
                        SizedBox(width: 8), Text('Thinking...', style: TextStyle(color: Colors.white54, fontSize: 11))]));
                      final m = _msgs[i]; final isAI = m['role'] == 'ai';
                      return Container(margin: const EdgeInsets.only(bottom: 6), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(color: isAI ? Colors.white12 : widget.subject.color, borderRadius: BorderRadius.circular(8)),
                          child: Text(m['text']!, style: const TextStyle(color: Colors.white, fontSize: 12, height: 1.4)));
                    },
                  )),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(child: TextField(controller: _ctrl, style: const TextStyle(color: Colors.white, fontSize: 12),
                        decoration: InputDecoration(hintText: 'Ask a question...', hintStyle: const TextStyle(color: Colors.white38, fontSize: 12),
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
  @override State<AITutorScreen> createState() => _AITutorScreenState();
}

class _AITutorScreenState extends State<AITutorScreen> {
  final _ctrl = TextEditingController(), _scroll = ScrollController();
  bool _aiLoading = false;
  String _selectedSubject = 'General';
  final List<Map<String, String>> _msgs = [
    {'role': 'ai', 'text': 'Hello! I\'m your FRONESIS AI Tutor powered by Groq. I can help you with any subject!\n\nWhat would you like to learn today?'},
  ];
  final _quickPrompts = ['Explain photosynthesis simply', 'Help me with fractions', 'What is a thesis statement?', 'Ano ang Katipunan?'];

  Future<void> _send([String? quickMsg]) async {
    final msg = quickMsg ?? _ctrl.text.trim();
    if (msg.isEmpty) return;
    setState(() { _msgs.add({'role': 'user', 'text': msg}); _ctrl.clear(); _aiLoading = true; });
    try {
      final history = _msgs.map((m) => {'role': m['role'] == 'ai' ? 'assistant' : 'user', 'content': m['text']!}).toList();
      final res = await ApiService.post('/ai/chat', {'message': msg, 'subject': _selectedSubject, 'conversation_history': history});
      setState(() => _msgs.add({'role': 'ai', 'text': res['response']}));
    } catch (_) {
      setState(() => _msgs.add({'role': 'ai', 'text': 'Sorry, could not connect. Make sure the backend is running.'}));
    } finally {
      setState(() => _aiLoading = false);
      await Future.delayed(const Duration(milliseconds: 100));
      if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    final grade = ApiService.grade;
    final subjects = getSubjectsForGrade(grade, ApiService.track);
    final subjectNames = ['General', ...subjects.map((s) => s.name)];

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(child: Column(children: [
        Container(color: kPrimary, padding: const EdgeInsets.fromLTRB(20,16,20,14), child: Column(children: [
          Row(children: [
            Container(width: 40, height: 40, decoration: BoxDecoration(color: kAccent, borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.auto_awesome, color: Colors.white, size: 20)),
            const SizedBox(width: 12),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('FRONESIS AI Tutor', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
              Text('Powered by Groq (Llama 3.1)', style: TextStyle(color: Colors.white54, fontSize: 11)),
            ])),
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: kGreen.withOpacity(0.3), borderRadius: BorderRadius.circular(6)),
                child: const Row(children: [Icon(Icons.circle, color: Color(0xFF4CAF50), size: 8), SizedBox(width: 4),
                  Text('Online', style: TextStyle(color: Colors.white70, fontSize: 11))])),
          ]),
          const SizedBox(height: 10),
          SizedBox(height: 32, child: ListView(scrollDirection: Axis.horizontal,
              children: subjectNames.map((s) => GestureDetector(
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
                child: Padding(padding: EdgeInsets.only(bottom: 10), child: Row(children: [
                  SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: kPrimary)),
                  SizedBox(width: 8), Text('FRONESIS is thinking...', style: TextStyle(color: Color(0xFF6B5B8A), fontSize: 12))])));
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
        if (_msgs.length <= 2) SizedBox(height: 44, child: ListView(scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: _quickPrompts.map((p) => GestureDetector(onTap: () => _send(p),
                child: Container(margin: const EdgeInsets.only(right: 8, bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(color: kPrimary.withOpacity(0.08), borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: kPrimary.withOpacity(0.2))),
                    child: Text(p, style: const TextStyle(fontSize: 11, color: kPrimary, fontWeight: FontWeight.w500))))).toList())),
        Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), color: Colors.white,
            child: Row(children: [
              Expanded(child: TextField(controller: _ctrl,
                  decoration: InputDecoration(hintText: 'Ask anything about $_selectedSubject...',
                      hintStyle: const TextStyle(color: Color(0xFF9080B0), fontSize: 13),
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
  @override State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<dynamic> _questions = [];
  List<int?> _answers = [];
  bool _loading = true, _submitted = false;
  int _score = 0, _currentQ = 0;

  @override void initState() { super.initState(); _load(); }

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
    if (_questions.isEmpty) return Scaffold(backgroundColor: kBg, body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Text('No quiz available for this subject yet', style: TextStyle(color: kPrimary, fontSize: 16)),
      const SizedBox(height: 8),
      const Text('Check back soon!', style: TextStyle(color: Color(0xFF6B5B8A), fontSize: 13)),
      const SizedBox(height: 16),
      ElevatedButton(onPressed: () => Navigator.pop(context), style: ElevatedButton.styleFrom(backgroundColor: kAccent),
          child: const Text('Go Back', style: TextStyle(color: Colors.white))),
    ])));

    final q = _questions[_currentQ];
    final opts = [q['option_a'], q['option_b'], q['option_c'], q['option_d']];
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(child: Column(children: [
        Container(color: kPrimary, padding: const EdgeInsets.fromLTRB(20,14,20,14), child: Row(children: [
          GestureDetector(onTap: () => Navigator.pop(context), child: const Icon(Icons.arrow_back, color: Colors.white, size: 22)),
          const SizedBox(width: 12),
          Expanded(child: Text('${widget.subject} Quiz', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700))),
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(8)),
              child: Text('${_currentQ + 1} / ${_questions.length}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600))),
        ])),
        Padding(padding: const EdgeInsets.all(16), child: ClipRRect(borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: (_currentQ + 1) / _questions.length,
                backgroundColor: const Color(0xFFD3D1C7), valueColor: const AlwaysStoppedAnimation<Color>(kAccent), minHeight: 6))),
        Expanded(child: SingleChildScrollView(padding: const EdgeInsets.symmetric(horizontal: 20), child: Column(children: [
          Container(width: double.infinity, padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: kPrimary, borderRadius: BorderRadius.circular(14)),
              child: Text(q['question'] as String, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600, height: 1.4))),
          const SizedBox(height: 20),
          ...List.generate(4, (i) {
            final sel = _answers[_currentQ] == i;
            return GestureDetector(onTap: () => setState(() => _answers[_currentQ] = i),
                child: Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: sel ? kAccent : Colors.white, borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: sel ? kAccent : const Color(0xFFE0D8F0), width: sel ? 2 : 1)),
                    child: Row(children: [
                      Container(width: 28, height: 28, decoration: BoxDecoration(color: sel ? Colors.white : kBg, shape: BoxShape.circle),
                          child: Center(child: Text(['A','B','C','D'][i], style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: sel ? kAccent : kPrimary)))),
                      const SizedBox(width: 12),
                      Expanded(child: Text(opts[i] as String, style: TextStyle(fontSize: 13, color: sel ? Colors.white : kPrimary, fontWeight: FontWeight.w500))),
                    ])));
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
    return Scaffold(backgroundColor: kBg, body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(children: [
      const SizedBox(height: 20),
      Container(width: 100, height: 100, decoration: BoxDecoration(color: passed ? kGreen : kAccent, shape: BoxShape.circle),
          child: Center(child: Text('$_score%', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)))),
      const SizedBox(height: 16),
      Text(passed ? '🎉 Great Job!' : '💪 Keep Practicing!', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: kPrimary)),
      Text(passed ? 'You passed!' : 'You need 75% to pass.', style: const TextStyle(fontSize: 14, color: Color(0xFF6B5B8A))),
      const SizedBox(height: 30),
      Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE0D8F0))), child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Subject', style: TextStyle(color: Color(0xFF6B5B8A))), Text(widget.subject, style: const TextStyle(fontWeight: FontWeight.w700, color: kPrimary))]),
        const Divider(height: 20),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Your Score', style: TextStyle(color: Color(0xFF6B5B8A))),
          Text('$_score%', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22, color: passed ? kGreen : kAccent))]),
        const SizedBox(height: 10),
        ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: _score / 100,
            backgroundColor: const Color(0xFFE0D8F0), valueColor: AlwaysStoppedAnimation<Color>(passed ? kGreen : kAccent), minHeight: 10)),
      ])),
      const SizedBox(height: 20),
      SizedBox(width: double.infinity, child: ElevatedButton(
          onPressed: () => setState(() { _submitted = false; _currentQ = 0; _answers = List.filled(_questions.length, null); }),
          style: ElevatedButton.styleFrom(backgroundColor: kPrimary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          child: const Text('Retake Quiz', style: TextStyle(fontWeight: FontWeight.w700)))),
      const SizedBox(height: 10),
      SizedBox(width: double.infinity, child: OutlinedButton(onPressed: () => Navigator.pop(context),
          style: OutlinedButton.styleFrom(foregroundColor: kPrimary, side: const BorderSide(color: kPrimary), padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          child: const Text('Back to Lesson', style: TextStyle(fontWeight: FontWeight.w600)))),
    ]))));
  }
}

// ─── PROFILE SCREEN ───────────────────────────────────────────────────────────
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _user, _progress;
  bool _loading = true;

  @override void initState() { super.initState(); _load(); }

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
    return ((m.first['modules_done'] ?? 0) as int) / (m.first['total_modules'] ?? 8);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(backgroundColor: kBg, body: Center(child: CircularProgressIndicator(color: kAccent)));

    final name  = _user?['name']  ?? 'Student';
    final grade = _user?['grade'] ?? 'Grade 7';
    final track = _user?['track'] ?? getDefaultTrack(grade);
    final email = _user?['email'] ?? '';
    final totalDone = _progress?['total_modules_done'] ?? 0;
    final avgScore  = _progress?['overall_avg'] ?? 0;
    final streak    = _progress?['streak_days'] ?? 0;
    final subjects  = getSubjectsForGrade(grade, track);
    final isJH = isJuniorHigh(grade);

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(child: SingleChildScrollView(child: Column(children: [
        Container(color: kPrimary, padding: const EdgeInsets.fromLTRB(20,20,20,24), child: Column(children: [
          CircleAvatar(radius: 44, backgroundColor: kAccent,
              child: Text(name.isNotEmpty ? name[0].toUpperCase() : 'S', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800))),
          const SizedBox(height: 12),
          Text(name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(email, style: const TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _badge(grade, kAccent.withOpacity(0.4)),
            const SizedBox(width: 8),
            _badge(isJH ? 'Junior High School' : track, kGreen.withOpacity(0.4)),
          ]),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _stat('$totalDone', 'Modules'),
            _div(),
            _stat('$avgScore%', 'Avg Score'),
            _div(),
            _stat('$streak', 'Day Streak'),
            _div(),
            _stat('${subjects.length}', 'Subjects'),
          ]),
        ])),

        Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // Curriculum info
          Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: kPurple.withOpacity(0.3))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [const Icon(Icons.school_outlined, color: kPrimary, size: 18), const SizedBox(width: 8),
                  const Text('My Curriculum', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kPrimary))]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Grade Level', style: TextStyle(fontSize: 11, color: Color(0xFF9080B0))),
                    Text(grade, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kPrimary)),
                  ])),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Track / Program', style: TextStyle(fontSize: 11, color: Color(0xFF9080B0))),
                    Text(isJH ? 'K-12 Junior High' : track, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kPrimary)),
                  ])),
                ]),
                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 4),
                Text('${subjects.length} subjects enrolled', style: const TextStyle(fontSize: 12, color: Color(0xFF6B5B8A))),
              ])),
          const SizedBox(height: 20),

          // Achievements
          const Text('ACHIEVEMENTS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: kPrimary, letterSpacing: 0.7)),
          const SizedBox(height: 10),
          SizedBox(height: 90, child: ListView(scrollDirection: Axis.horizontal, children: [
            _achievement('🎓', 'Enrolled', 'Started learning', true),
            _achievement('📚', 'First Lesson', 'Complete 1 lesson', totalDone >= 1),
            _achievement('🔥', '3-Day Streak', 'Study 3 days in a row', streak >= 3),
            _achievement('⭐', 'High Scorer', 'Get 80%+ on a quiz', avgScore >= 80),
            _achievement('🏆', 'Module Master', 'Complete 10 modules', totalDone >= 10),
          ])),
          const SizedBox(height: 20),

          // Subject progress
          const Text('SUBJECT PROGRESS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: kPrimary, letterSpacing: 0.7)),
          const SizedBox(height: 10),
          Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE0D8F0))),
              child: Column(children: subjects.map((s) => Padding(padding: const EdgeInsets.only(bottom: 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(s.icon, style: const TextStyle(fontSize: 16)), const SizedBox(width: 8),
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

          // Settings
          const Text('SETTINGS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: kPrimary, letterSpacing: 0.7)),
          const SizedBox(height: 10),
          ...[
            {'icon': Icons.person_outline, 'label': 'Edit Profile', 'sub': name, 'logout': false, 'color': kPrimary},
            {'icon': Icons.notifications_outlined, 'label': 'Notifications', 'sub': 'Enabled', 'logout': false, 'color': kBlue},
            {'icon': Icons.language_outlined, 'label': 'Language', 'sub': 'English / Filipino', 'logout': false, 'color': kBrown},
            {'icon': Icons.help_outline, 'label': 'Help & Support', 'sub': 'FAQs & Contact', 'logout': false, 'color': kPrimary},
            {'icon': Icons.logout, 'label': 'Log Out', 'sub': 'See you soon!', 'logout': true, 'color': kAccent},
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
          Center(child: Text('FRONESIS AI v1.0.0 · Made for Filipino Students 🇵🇭', style: TextStyle(fontSize: 10, color: Colors.grey.shade400))),
          const SizedBox(height: 20),
        ])),
      ]))),
    );
  }

  Widget _badge(String t, Color c) => Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(10)),
      child: Text(t, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)));
  Widget _stat(String v, String l) => Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Column(children: [
    Text(v, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
    Text(l, style: const TextStyle(color: Colors.white54, fontSize: 10))]));
  Widget _div() => Container(width: 1, height: 28, color: Colors.white24);
  Widget _achievement(String emoji, String title, String desc, bool earned) => Container(
      width: 100, margin: const EdgeInsets.only(right: 10), padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: earned ? kPrimary : Colors.white, borderRadius: BorderRadius.circular(12),
          border: Border.all(color: earned ? kPrimary : const Color(0xFFE0D8F0))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(emoji, style: TextStyle(fontSize: 20, color: earned ? null : const Color(0xFFD0D0D0))),
        const Spacer(),
        Text(title, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: earned ? Colors.white : const Color(0xFF9080B0))),
        Text(desc, style: TextStyle(fontSize: 9, color: earned ? Colors.white60 : const Color(0xFFB0B0B0)), maxLines: 1, overflow: TextOverflow.ellipsis),
      ]));
}