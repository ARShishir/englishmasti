-- ============================================================================
-- ENGLISH MASTI - SUPABASE DATABASE SCHEMA
-- ============================================================================
-- This SQL script sets up the complete database schema for the English
-- learning platform. It includes all tables, functions, and initial data.
-- ============================================================================

-- ============================================================================
-- 1. DROP EXISTING TABLES (Clean slate)
-- ============================================================================

DROP TABLE IF EXISTS quiz_results CASCADE;
DROP TABLE IF EXISTS practice_attempts CASCADE;
DROP TABLE IF EXISTS user_favorites CASCADE;
DROP TABLE IF EXISTS user_progress CASCADE;
DROP TABLE IF EXISTS daily_streaks CASCADE;
DROP TABLE IF EXISTS practice_questions CASCADE;
DROP TABLE IF EXISTS vocabulary CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- Drop functions if exist
DROP FUNCTION IF EXISTS increment_xp(uuid, integer) CASCADE;
DROP FUNCTION IF EXISTS update_daily_streak(uuid) CASCADE;

-- ============================================================================
-- 2. USERS TABLE (User Profile Data)
-- ============================================================================

CREATE TABLE users (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  avatar VARCHAR(10) DEFAULT '👤',
  total_words_learned INTEGER DEFAULT 0,
  daily_streak INTEGER DEFAULT 0,
  accuracy FLOAT DEFAULT 0.0,
  total_xp INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_created_at ON users(created_at DESC);

-- ============================================================================
-- 3. VOCABULARY TABLE (Vocabulary Words)
-- ============================================================================

CREATE TABLE vocabulary (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  word VARCHAR(255) NOT NULL UNIQUE,
  part_of_speech VARCHAR(50) NOT NULL,
  meaning TEXT NOT NULL,
  bangla VARCHAR(255) NOT NULL,
  synonyms TEXT[] DEFAULT '{}',
  examples TEXT[] DEFAULT '{}',
  level VARCHAR(50) NOT NULL CHECK (level IN ('Beginner', 'Intermediate', 'Advanced')),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_vocabulary_level ON vocabulary(level);
CREATE INDEX idx_vocabulary_word ON vocabulary(word);
CREATE INDEX idx_vocabulary_created_at ON vocabulary(created_at DESC);

-- ============================================================================
-- 4. PRACTICE QUESTIONS TABLE (Practice Questions)
-- ============================================================================

CREATE TABLE practice_questions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  type VARCHAR(50) NOT NULL CHECK (type IN ('multiple_choice', 'fill_blank', 'true_false', 'matching')),
  question TEXT NOT NULL,
  options TEXT[] NOT NULL,
  correct_answer VARCHAR(500) NOT NULL,
  explanation TEXT NOT NULL,
  level VARCHAR(50) NOT NULL CHECK (level IN ('Beginner', 'Intermediate', 'Advanced')),
  vocabulary_id UUID REFERENCES vocabulary(id) ON DELETE SET NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_practice_questions_level ON practice_questions(level);
CREATE INDEX idx_practice_questions_type ON practice_questions(type);
CREATE INDEX idx_practice_questions_vocabulary_id ON practice_questions(vocabulary_id);
CREATE INDEX idx_practice_questions_created_at ON practice_questions(created_at DESC);

-- ============================================================================
-- 5. PRACTICE ATTEMPTS TABLE (User Practice Session Records)
-- ============================================================================

CREATE TABLE practice_attempts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  question_id UUID NOT NULL REFERENCES practice_questions(id) ON DELETE CASCADE,
  user_answer VARCHAR(500) NOT NULL,
  is_correct BOOLEAN NOT NULL DEFAULT FALSE,
  xp_gained INTEGER NOT NULL DEFAULT 0,
  attempted_at TIMESTAMP WITH TIME ZONE NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_practice_attempts_user_id ON practice_attempts(user_id);
CREATE INDEX idx_practice_attempts_question_id ON practice_attempts(question_id);
CREATE INDEX idx_practice_attempts_user_created ON practice_attempts(user_id, created_at DESC);

-- ============================================================================
-- 6. DAILY STREAKS TABLE (User Daily Practice Tracking)
-- ============================================================================

CREATE TABLE daily_streaks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
  streak_count INTEGER NOT NULL DEFAULT 1,
  last_practice_date DATE NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_daily_streaks_user_id ON daily_streaks(user_id);

-- ============================================================================
-- 7. USER PROGRESS TABLE (Individual Vocabulary Progress)
-- ============================================================================

CREATE TABLE user_progress (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  vocabulary_id UUID NOT NULL REFERENCES vocabulary(id) ON DELETE CASCADE,
  attempts INTEGER NOT NULL DEFAULT 1,
  correct INTEGER NOT NULL DEFAULT 0,
  mastered BOOLEAN NOT NULL DEFAULT FALSE,
  last_attempt TIMESTAMP WITH TIME ZONE NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(user_id, vocabulary_id)
);

CREATE INDEX idx_user_progress_user_id ON user_progress(user_id);
CREATE INDEX idx_user_progress_vocabulary_id ON user_progress(vocabulary_id);
CREATE INDEX idx_user_progress_mastered ON user_progress(mastered);

-- ============================================================================
-- 8. USER FAVORITES TABLE (Bookmarked Vocabulary)
-- ============================================================================

CREATE TABLE user_favorites (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  vocabulary_id UUID NOT NULL REFERENCES vocabulary(id) ON DELETE CASCADE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(user_id, vocabulary_id)
);

CREATE INDEX idx_user_favorites_user_id ON user_favorites(user_id);
CREATE INDEX idx_user_favorites_vocabulary_id ON user_favorites(vocabulary_id);

-- ============================================================================
-- 9. QUIZ RESULTS TABLE (Quiz Performance History)
-- ============================================================================

CREATE TABLE quiz_results (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  score INTEGER NOT NULL,
  total_questions INTEGER NOT NULL,
  accuracy FLOAT NOT NULL,
  completed_at TIMESTAMP WITH TIME ZONE NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_quiz_results_user_id ON quiz_results(user_id);
CREATE INDEX idx_quiz_results_completed_at ON quiz_results(completed_at DESC);

-- ============================================================================
-- 10. FUNCTIONS - RPC METHODS
-- ============================================================================

-- Function to increment XP for a user
CREATE OR REPLACE FUNCTION increment_xp(user_id UUID, xp INTEGER)
RETURNS void AS $$
BEGIN
  UPDATE users
  SET total_xp = total_xp + xp
  WHERE id = user_id;
END;
$$ LANGUAGE plpgsql;

-- Function to update daily streak
CREATE OR REPLACE FUNCTION update_daily_streak(user_id UUID)
RETURNS void AS $$
BEGIN
  INSERT INTO daily_streaks (user_id, streak_count, last_practice_date)
  VALUES (user_id, 1, CURRENT_DATE)
  ON CONFLICT (user_id) DO UPDATE
  SET
    streak_count = CASE
      WHEN daily_streaks.last_practice_date = CURRENT_DATE - INTERVAL '1 day'
      THEN daily_streaks.streak_count + 1
      ELSE 1
    END,
    last_practice_date = CURRENT_DATE,
    updated_at = NOW();
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- 11. ROW LEVEL SECURITY (RLS) - ENABLE FOR PROTECTED TABLES
-- ============================================================================

-- Enable RLS on sensitive tables
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_favorites ENABLE ROW LEVEL SECURITY;
ALTER TABLE practice_attempts ENABLE ROW LEVEL SECURITY;
ALTER TABLE daily_streaks ENABLE ROW LEVEL SECURITY;
ALTER TABLE quiz_results ENABLE ROW LEVEL SECURITY;

-- Users can only view/edit their own profile
CREATE POLICY users_select_policy ON users FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY users_update_policy ON users FOR UPDATE
  USING (auth.uid() = id);

-- Users can only view/edit their own progress
CREATE POLICY user_progress_select_policy ON user_progress FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY user_progress_insert_policy ON user_progress FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY user_progress_update_policy ON user_progress FOR UPDATE
  USING (auth.uid() = user_id);

-- Users can only manage their own favorites
CREATE POLICY user_favorites_select_policy ON user_favorites FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY user_favorites_insert_policy ON user_favorites FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY user_favorites_delete_policy ON user_favorites FOR DELETE
  USING (auth.uid() = user_id);

-- Users can only view their own practice attempts
CREATE POLICY practice_attempts_select_policy ON practice_attempts FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY practice_attempts_insert_policy ON practice_attempts FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Users can only view their own daily streak
CREATE POLICY daily_streaks_select_policy ON daily_streaks FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY daily_streaks_insert_policy ON daily_streaks FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY daily_streaks_update_policy ON daily_streaks FOR UPDATE
  USING (auth.uid() = user_id);

-- Users can only view their own quiz results
CREATE POLICY quiz_results_select_policy ON quiz_results FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY quiz_results_insert_policy ON quiz_results FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Everyone can read vocabulary and practice questions (public tables)
CREATE POLICY vocabulary_select_policy ON vocabulary FOR SELECT
  USING (true);

CREATE POLICY practice_questions_select_policy ON practice_questions FOR SELECT
  USING (true);

-- ============================================================================
-- 12. SAMPLE DATA - VOCABULARY
-- ============================================================================

INSERT INTO vocabulary (word, part_of_speech, meaning, bangla, synonyms, examples, level)
VALUES
('Serendipity', 'Noun', 'The occurrence of events by chance in a happy or beneficial way', 'সৌভাগ্য', '{"luck", "fortune", "chance"}', '{"Meeting her was pure serendipity", "It was serendipity that I found this book"}', 'Advanced'),
('Eloquent', 'Adjective', 'Fluent or persuasive in speaking or writing', 'বাগ্মী', '{"articulate", "fluent", "expressive"}', '{"He gave an eloquent speech", "Her eloquent words moved the audience"}', 'Intermediate'),
('Ephemeral', 'Adjective', 'Lasting for a very short time', 'ক্ষণস্থায়ী', '{"temporary", "transitory", "fleeting"}', '{"The beauty of cherry blossoms is ephemeral", "Happiness is ephemeral"}', 'Advanced'),
('Pragmatic', 'Adjective', 'Dealing with things in a realistic and practical way', 'ব্যবহারিক', '{"practical", "realistic", "sensible"}', '{"We took a pragmatic approach to the problem", "Her pragmatic solutions saved time"}', 'Intermediate'),
('Benevolent', 'Adjective', 'Kind and generous', 'দয়ালু', '{"kind", "generous", "compassionate"}', '{"A benevolent ruler cares for his people", "The benevolent organization helped thousands"}', 'Advanced'),
('Meticulous', 'Adjective', 'Showing great attention to detail; very careful and precise', 'সতর্ক', '{"careful", "precise", "thorough"}', '{"She is meticulous about her work", "His meticulous planning ensured success"}', 'Intermediate'),
('Vivid', 'Adjective', 'Producing powerful, clear images in the mind', 'প্রাণবন্ত', '{"bright", "lively", "striking"}', '{"The vivid colors of the sunset took our breath away", "He painted a vivid picture of the scene"}', 'Beginner'),
('Resilient', 'Adjective', 'Able to recover quickly from difficulties', 'দৃঢ়প্রতিজ্ঞ', '{"strong", "tough", "flexible"}', '{"She is resilient despite her challenges", "The community showed a resilient spirit"}', 'Intermediate'),
('Ambiguous', 'Adjective', 'Open to more than one interpretation; unclear', 'অস্পষ্ট', '{"unclear", "vague", "indefinite"}', '{"His statement was ambiguous and confusing", "The meaning is ambiguous"}', 'Advanced'),
('Luminous', 'Adjective', 'Full of or shining with light; bright', 'উজ্জ্বল', '{"bright", "shining", "glowing"}', '{"The luminous moon lit up the night sky", "Her luminous smile brightened the room"}', 'Intermediate'),
('Persevere', 'Verb', 'To continue doing something despite difficulty', 'অধ্যবসায়ী', '{"persist", "continue", "endure"}', '{"He persevered through hard times", "If you persevere, you will succeed"}', 'Intermediate'),
('Ubiquitous', 'Adjective', 'Present, appearing, or found everywhere', 'সর্বত্র বিদ্যমান', '{"everywhere", "universal", "omnipresent"}', '{"Smartphones are ubiquitous in modern society", "Social media is ubiquitous"}', 'Advanced'),
('Diligent', 'Adjective', 'Having or showing care and effort in one''s work', 'পরিশ্রমী', '{"hardworking", "careful", "thorough"}', '{"A diligent student studies regularly", "His diligent efforts paid off"}', 'Beginner'),
('Serene', 'Adjective', 'Calm, peaceful, and untroubled', 'শান্ত', '{"calm", "peaceful", "tranquil"}', '{"The serene landscape relaxed everyone", "She maintained a serene expression"}', 'Intermediate'),
('Candid', 'Adjective', 'Truthful and straightforward; frank', 'সৎ', '{"honest", "frank", "forthright"}', '{"Please be candid with me", "Her candid opinion was appreciated"}', 'Intermediate'),
('Abundant', 'Adjective', 'Existing or available in large quantities', 'প্রচুর', '{"plentiful", "copious", "ample"}', '{"The garden had abundant flowers", "Abundant resources helped the project"}', 'Beginner'),
('Awkward', 'Adjective', 'Causing difficulty or discomfort', 'বিশ্রী', '{"uncomfortable", "clumsy", "ungainly"}', '{"There was an awkward silence in the room", "He felt awkward at the party"}', 'Beginner'),
('Brief', 'Adjective', 'Short in duration or length', 'সংক্ষিপ্ত', '{"short", "concise", "fleeting"}', '{"The meeting was brief", "A brief moment in time"}', 'Beginner'),
('Capable', 'Adjective', 'Having the power or skill to do something', 'সক্ষম', '{"able", "competent", "skilled"}', '{"She is capable of great things", "A capable team leader"}', 'Beginner'),
('Careful', 'Adjective', 'Giving attention to avoiding harm or mistakes', 'সাবধানী', '{"cautious", "prudent", "wary"}', '{"Be careful with that glass", "A careful driver follows all rules"}', 'Beginner'),
('Cheerful', 'Adjective', 'Noticeably happy and optimistic', 'আনন্দময়', '{"happy", "joyful", "gay"}', '{"She has a cheerful disposition", "A cheerful smile brightened the day"}', 'Beginner'),
('Clear', 'Adjective', 'Easy to understand; not confusing', 'স্পষ্ট', '{"obvious", "evident", "transparent"}', '{"The instructions were clear", "A clear day with no clouds"}', 'Beginner'),
('Clever', 'Adjective', 'Quick to understand or learn things', 'চতুর', '{"intelligent", "smart", "witty"}', '{"A clever solution to the problem", "He is a clever student"}', 'Beginner'),
('Cold', 'Adjective', 'Low in temperature', 'ঠান্ডা', '{"chilly", "cool", "frigid"}', '{"It is cold outside", "A cold drink refreshed them"}', 'Beginner'),
('Colorful', 'Adjective', 'Having bright or varied colors', 'রঙিন', '{"vibrant", "vivid", "multicolored"}', '{"A colorful painting adorned the wall", "Colorful flowers filled the garden"}', 'Beginner'),
('Common', 'Adjective', 'Occurring or existing frequently', 'সাধারণ', '{"ordinary", "frequent", "typical"}', '{"This is a common disease", "Common mistakes in English"}', 'Beginner'),
('Confusing', 'Adjective', 'Making someone bewildered or unclear', 'বিভ্রান্তকর', '{"unclear", "perplexing", "baffling"}', '{"The instructions were confusing", "A confusing situation arose"}', 'Beginner'),
('Cozy', 'Adjective', 'Warm and comfortable', 'আরামদায়ক', '{"comfortable", "snug", "warm"}', '{"A cozy room by the fireplace", "Cozy atmosphere in the cafe"}', 'Beginner'),
('Crazy', 'Adjective', 'Mad or insane', 'পাগল', '{"insane", "wild", "mad"}', '{"That is a crazy idea", "He is crazy about music"}', 'Beginner'),
('Cruel', 'Adjective', 'Causing pain or suffering intentionally', 'নিষ্ঠুর', '{"unkind", "harsh", "brutal"}', '{"Cruel treatment of animals", "A cruel remark hurt her"}', 'Beginner'),
('Curious', 'Adjective', 'Eager to know or learn something', 'কৌতূহলী', '{"inquisitive", "interested", "nosy"}', '{"A curious child asks many questions", "Curious about what happened"}', 'Beginner'),
('Dark', 'Adjective', 'Absence of light', 'অন্ধকার', '{"dim", "shadowy", "black"}', '{"A dark room frightened the child", "Dark clouds gathered"}', 'Beginner'),
('Deaf', 'Adjective', 'Unable to hear', 'বধির', '{"hard of hearing", "unhearing"}', '{"He is deaf in one ear", "Deaf to their pleas"}', 'Beginner'),
('Dear', 'Adjective', 'Beloved or precious', 'প্রিয়', '{"beloved", "precious", "valued"}', '{"A dear friend helped me", "Dear to my heart"}', 'Beginner'),
('Deep', 'Adjective', 'Extending far from top to bottom', 'গভীর', '{"profound", "abysmal", "bottomless"}', '{"A deep well", "Deep thoughts about life"}', 'Beginner'),
('Delicate', 'Adjective', 'Easily damaged or hurt', 'সূক্ষ্ম', '{"fragile", "tender", "dainty"}', '{"Delicate flowers need care", "A delicate situation required caution"}', 'Beginner'),
('Delighted', 'Adjective', 'Feeling great pleasure', 'আনন্দিত', '{"happy", "pleased", "joyful"}', '{"Delighted with the gift", "A delighted smile"}', 'Beginner'),
('Dependent', 'Adjective', 'Relying on someone or something', 'নির্ভরশীল', '{"reliant", "contingent", "needy"}', '{"Dependent on parents for support", "Dependent variable in statistics"}', 'Intermediate'),
('Different', 'Adjective', 'Not the same as another', 'ভিন্ন', '{"distinct", "unlike", "various"}', '{"Each person is different", "Different opinions on the matter"}', 'Beginner'),
('Difficult', 'Adjective', 'Hard to do or understand', 'কঠিন', '{"hard", "challenging", "tough"}', '{"A difficult math problem", "Difficult to understand"}', 'Beginner'),
('Dirty', 'Adjective', 'Not clean', 'ময়লা', '{"unclean", "soiled", "filthy"}', '{"Dirty clothes need washing", "Dirty water cannot be used"}', 'Beginner'),
('Disabled', 'Adjective', 'Unable to function normally', 'প্রতিবন্ধী', '{"incapacitated", "impaired", "crippled"}', '{"A disabled person uses a wheelchair", "Disabled due to illness"}', 'Beginner'),
('Disagreeable', 'Adjective', 'Not to ones liking; unpleasant', 'অপ্রীতিকর', '{"unpleasant", "unpalatable", "offensive"}', '{"A disagreeable smell", "Disagreeable weather"}', 'Intermediate'),
('Disapproving', 'Adjective', 'Expressing disapproval', 'অনুমোদনবিরোধী', '{"critical", "censorious", "condemning"}', '{"A disapproving look", "Disapproving comments"}', 'Intermediate'),
('Discreet', 'Adjective', 'Careful and tactful', 'বিচক্ষণ', '{"careful", "prudent", "tactful"}', '{"A discreet person keeps secrets", "Discreet inquiries"}', 'Intermediate'),
('Distant', 'Adjective', 'Far away in space or time', 'দূর', '{"far", "remote", "isolated"}', '{"A distant mountain", "Distant memories"}', 'Beginner'),
('Distraught', 'Adjective', 'Deeply upset and agitated', 'বিভ্রান্ত', '{"upset", "agitated", "frantic"}', '{"Distraught over the loss", "She looked distraught"}', 'Advanced'),
('Diverse', 'Adjective', 'Showing great diversity', 'বৈচিত্র্যময়', '{"varied", "varied", "assorted"}', '{"Diverse cultures in the city", "A diverse team brings different perspectives"}', 'Intermediate'),
('Dull', 'Adjective', 'Not bright or shiny', 'নিস্তেজ', '{"drab", "dim", "boring"}', '{"Dull colors in winter", "A dull conversation"}', 'Beginner'),
('Dynamic', 'Adjective', 'Characterized by energy and effective action', 'গতিশীল', '{"energetic", "vigorous", "lively"}', '{"A dynamic leader", "Dynamic growth of the company"}', 'Intermediate'),
('Eager', 'Adjective', 'Keen to do something', 'আগ্রহী', '{"keen", "enthusiastic", "avid"}', '{"Eager to learn", "An eager student"}', 'Beginner'),
('Early', 'Adjective', 'Before the expected or planned time', 'প্রাথমিক', '{"premature", "initial", "preliminary"}', '{"Early morning walk", "An early arrival"}', 'Beginner'),
('Easy', 'Adjective', 'Not difficult', 'সহজ', '{"simple", "effortless", "uncomplicated"}', '{"An easy task", "Easy to understand"}', 'Beginner'),
('Economic', 'Adjective', 'Relating to economy or money', 'অর্থনৈতিক', '{"financial", "fiscal", "monetary"}', '{"Economic growth", "Economic crisis"}', 'Intermediate'),
('Economical', 'Adjective', 'Using money or resources carefully', 'সাশ্রয়ী', '{"thrifty", "frugal", "cost-effective"}', '{"An economical car uses less fuel", "Economical shopping"}', 'Intermediate'),
('Edible', 'Adjective', 'Suitable to eat', 'খাদ্যোপযোগী', '{"eatable", "palatable"}', '{"Edible plants", "Only edible fish"}', 'Intermediate'),
('Educated', 'Adjective', 'Having received formal education', 'শিক্ষিত', '{"learned", "scholarly", "cultured"}', '{"An educated person", "Educated guess based on knowledge"}', 'Intermediate'),
('Effective', 'Adjective', 'Successful in producing results', 'কার্যকর', '{"efficient", "productive", "successful"}', '{"An effective medicine", "Effective communication"}', 'Intermediate'),
('Efficient', 'Adjective', 'Achieving maximum productivity', 'দক্ষ', '{"effective", "competent", "capable"}', '{"An efficient worker", "Efficient system"}', 'Intermediate'),
('Elaborate', 'Adjective', 'Detailed and complicated', 'বিস্তারিত', '{"detailed", "intricate", "complex"}', '{"An elaborate plan", "Elaborate decorations"}', 'Intermediate'),
('Elastic', 'Adjective', 'Able to stretch and return to original shape', 'স্থিতিস্থাপক', '{"flexible", "stretchy", "springy"}', '{"Elastic band", "Elastic properties of rubber"}', 'Intermediate'),
('Elegant', 'Adjective', 'Gracefully stylish and fashionable', 'মার্জিত', '{"stylish", "refined", "graceful"}', '{"An elegant dress", "Elegant solution to the problem"}', 'Intermediate'),
('Elementary', 'Adjective', 'Simple and basic', 'প্রাথমিক', '{"basic", "simple", "fundamental"}', '{"Elementary school", "Elementary my dear Watson"}', 'Intermediate'),
('Eligible', 'Adjective', 'Having the right to do something', 'যোগ্য', '{"qualified", "fit", "suitable"}', '{"Eligible to vote", "Eligible for the job"}', 'Intermediate'),
('Eminent', 'Adjective', 'Famous and respected in a particular field', 'বিশিষ্ট', '{"famous", "distinguished", "renowned"}', '{"An eminent scientist made the discovery", "Eminent scholars gathered"}', 'Intermediate');

-- ============================================================================
-- 13. SAMPLE DATA - PRACTICE QUESTIONS (50 Questions)
-- ============================================================================

-- Serendipity Questions
INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'multiple_choice',
  'What is the meaning of "Serendipity"?',
  ARRAY['Bad luck', 'The occurrence of events by chance in a beneficial way', 'Planned success', 'A type of disease'],
  'The occurrence of events by chance in a beneficial way',
  'Serendipity refers to finding something valuable by chance or luck. Example: Meeting her was pure serendipity.',
  'Advanced',
  id
FROM vocabulary WHERE word = 'Serendipity'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'true_false',
  'Serendipity means something planned and expected.',
  ARRAY['True', 'False'],
  'False',
  'Serendipity means something happening by chance and luck, not planned.',
  'Advanced',
  id
FROM vocabulary WHERE word = 'Serendipity'
LIMIT 1;

-- Eloquent Questions
INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'multiple_choice',
  'Which word is a synonym for "Eloquent"?',
  ARRAY['Silent', 'Fluent', 'Rude', 'Confused'],
  'Fluent',
  'Eloquent means fluent or persuasive in speaking or writing. Fluent is the closest synonym.',
  'Intermediate',
  id
FROM vocabulary WHERE word = 'Eloquent'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'fill_blank',
  'The _______ speaker captivated the entire audience.',
  ARRAY['Eloquent', 'Quiet', 'Silent', 'Confused'],
  'Eloquent',
  'An eloquent speaker speaks fluently and persuasively.',
  'Intermediate',
  id
FROM vocabulary WHERE word = 'Eloquent'
LIMIT 1;

-- Ephemeral Questions
INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'true_false',
  'Is "Ephemeral" something that lasts a long time?',
  ARRAY['True', 'False'],
  'False',
  'Ephemeral means lasting for a very short time, so it does NOT last a long time.',
  'Advanced',
  id
FROM vocabulary WHERE word = 'Ephemeral'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'multiple_choice',
  'Which of these is ephemeral?',
  ARRAY['A permanent building', 'A soap bubble', 'Stone monuments', 'Diamond rings'],
  'A soap bubble',
  'A soap bubble lasts only a short time, making it ephemeral.',
  'Advanced',
  id
FROM vocabulary WHERE word = 'Ephemeral'
LIMIT 1;

-- Pragmatic Questions
INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'multiple_choice',
  '"Pragmatic" approach means handling things in which way?',
  ARRAY['Theoretical way', 'Realistic and practical way', 'Imaginative way', 'Complicated way'],
  'Realistic and practical way',
  'Pragmatic deals with things in a realistic and practical way, not theoretical or imaginative.',
  'Intermediate',
  id
FROM vocabulary WHERE word = 'Pragmatic'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'true_false',
  'A pragmatic person focuses on theory rather than practice.',
  ARRAY['True', 'False'],
  'False',
  'A pragmatic person focuses on practical results, not just theory.',
  'Intermediate',
  id
FROM vocabulary WHERE word = 'Pragmatic'
LIMIT 1;

-- Benevolent Questions
INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'multiple_choice',
  'What is a "Benevolent" person like?',
  ARRAY['Rude and aggressive', 'Kind and generous', 'Lazy and careless', 'Dishonest'],
  'Kind and generous',
  'Benevolent means kind and generous. A benevolent person shows compassion and generosity.',
  'Advanced',
  id
FROM vocabulary WHERE word = 'Benevolent'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'fill_blank',
  'The _______ king gave food to all hungry people.',
  ARRAY['Cruel', 'Benevolent', 'Selfish', 'Proud'],
  'Benevolent',
  'A benevolent king is kind and generous to his people.',
  'Advanced',
  id
FROM vocabulary WHERE word = 'Benevolent'
LIMIT 1;

-- Meticulous Questions
INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'multiple_choice',
  'If someone is "Meticulous", they are:',
  ARRAY['Careless', 'Lazy', 'Very careful and precise', 'Quick and hasty'],
  'Very careful and precise',
  'Meticulous means showing great attention to detail and being very careful and precise.',
  'Intermediate',
  id
FROM vocabulary WHERE word = 'Meticulous'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'true_false',
  'A meticulous worker does sloppy work.',
  ARRAY['True', 'False'],
  'False',
  'A meticulous worker is very careful and pays attention to detail.',
  'Intermediate',
  id
FROM vocabulary WHERE word = 'Meticulous'
LIMIT 1;

-- Vivid Questions
INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'fill_blank',
  'The _______ colors of the painting caught everyones attention.',
  ARRAY['Vivid', 'Dull', 'Boring', 'Pale'],
  'Vivid',
  'Vivid means producing powerful, clear images. The blank should be filled with "Vivid".',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Vivid'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'multiple_choice',
  '"Vivid" means having what kind of colors or images?',
  ARRAY['Faint and weak', 'Bright and clear', 'Dull and boring', 'Dark and gloomy'],
  'Bright and clear',
  'Vivid means bright, clear, and producing strong mental images.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Vivid'
LIMIT 1;

-- Resilient Questions
INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'multiple_choice',
  'A "Resilient" person can:',
  ARRAY['Break easily', 'Recover quickly from difficulties', 'Never face problems', 'Avoid challenges'],
  'Recover quickly from difficulties',
  'Resilient means able to recover quickly from difficulties and bounce back.',
  'Intermediate',
  id
FROM vocabulary WHERE word = 'Resilient'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'true_false',
  'A resilient person gives up easily when facing challenges.',
  ARRAY['True', 'False'],
  'False',
  'A resilient person can recover quickly from difficulties and keep going.',
  'Intermediate',
  id
FROM vocabulary WHERE word = 'Resilient'
LIMIT 1;

-- Ambiguous Questions
INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'true_false',
  'An "Ambiguous" statement is always very clear.',
  ARRAY['True', 'False'],
  'False',
  'Ambiguous means open to more than one interpretation or unclear, so it is NOT clear.',
  'Advanced',
  id
FROM vocabulary WHERE word = 'Ambiguous'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'multiple_choice',
  'Which sentence is ambiguous?',
  ARRAY['The cat sat on the mat', 'Time flies like an arrow', 'Two plus two equals four', 'Water is wet'],
  'Time flies like an arrow',
  'This can mean time passes quickly OR insects fly in the manner of an arrow, making it ambiguous.',
  'Advanced',
  id
FROM vocabulary WHERE word = 'Ambiguous'
LIMIT 1;

-- Luminous Questions
INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'multiple_choice',
  '"Luminous" means:',
  ARRAY['Dark', 'Shining with light', 'Heavy', 'Soft'],
  'Shining with light',
  'Luminous means full of or shining with light; bright and glowing.',
  'Intermediate',
  id
FROM vocabulary WHERE word = 'Luminous'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'fill_blank',
  'The _______ stars lit up the night sky.',
  ARRAY['Dark', 'Luminous', 'Cold', 'Distant'],
  'Luminous',
  'Luminous stars shine brightly with light.',
  'Intermediate',
  id
FROM vocabulary WHERE word = 'Luminous'
LIMIT 1;

-- Additional Practice Questions for more vocabulary
INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'multiple_choice',
  'What does "Persevere" mean?',
  ARRAY['Give up', 'Continue despite difficulty', 'Run away', 'Complain constantly'],
  'Continue despite difficulty',
  'Persevere means to continue doing something despite difficulty or obstacles.',
  'Intermediate',
  id
FROM vocabulary WHERE word = 'Persevere'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'true_false',
  'Ubiquitous means rare and hard to find.',
  ARRAY['True', 'False'],
  'False',
  'Ubiquitous means present everywhere and commonly found, not rare.',
  'Advanced',
  id
FROM vocabulary WHERE word = 'Ubiquitous'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'multiple_choice',
  'A "Diligent" student is:',
  ARRAY['Lazy', 'Hardworking and careful', 'Always absent', 'Never studies'],
  'Hardworking and careful',
  'Diligent means showing care and effort in one''s work.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Diligent'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'fill_blank',
  'The _______ beach relaxed everyone after a stressful week.',
  ARRAY['Noisy', 'Serene', 'Crowded', 'Chaotic'],
  'Serene',
  'A serene place is calm, peaceful, and untroubled.',
  'Intermediate',
  id
FROM vocabulary WHERE word = 'Serene'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'multiple_choice',
  'What does "Candid" mean?',
  ARRAY['Shy', 'Truthful and straightforward', 'Dishonest', 'Quiet'],
  'Truthful and straightforward',
  'Candid means truthful, honest, and frank in expressing opinions.',
  'Intermediate',
  id
FROM vocabulary WHERE word = 'Candid'
LIMIT 1;

-- Additional random questions for other vocabulary
INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'multiple_choice',
  'Which of the following describes something "Abundant"?',
  ARRAY['Scarce', 'Plentiful in large quantities', 'Rare', 'Limited'],
  'Plentiful in large quantities',
  'Abundant means existing or available in large quantities.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Abundant'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'true_false',
  'An "Awkward" situation is comfortable and pleasant.',
  ARRAY['True', 'False'],
  'False',
  'Awkward situations cause difficulty or discomfort.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Awkward'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'fill_blank',
  'The meeting was very _______, lasting only 15 minutes.',
  ARRAY['Long', 'Brief', 'Detailed', 'Extensive'],
  'Brief',
  'Brief means short in duration or length.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Brief'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'multiple_choice',
  'A "Capable" person is:',
  ARRAY['Weak', 'Helpless', 'Having the power to do something', 'Unable'],
  'Having the power to do something',
  'Capable means having the power or skill to do something.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Capable'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'true_false',
  'You should be careful to avoid harm and mistakes.',
  ARRAY['True', 'False'],
  'True',
  'Careful means giving attention to avoiding harm or mistakes.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Careful'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'fill_blank',
  'His _______ attitude made everyone around him smile.',
  ARRAY['Sad', 'Cheerful', 'Angry', 'Worried'],
  'Cheerful',
  'Cheerful means noticeably happy and optimistic.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Cheerful'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'multiple_choice',
  'Which instruction is "Clear"?',
  ARRAY['Confusing', 'Unclear', 'Easy to understand', 'Vague'],
  'Easy to understand',
  'Clear means easy to understand and not confusing.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Clear'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'true_false',
  'A "Clever" person is quick to learn.',
  ARRAY['True', 'False'],
  'True',
  'Clever means quick to understand or learn things.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Clever'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'fill_blank',
  'It is very _______ outside today; bring a warm jacket.',
  ARRAY['Hot', 'Warm', 'Cold', 'Sunny'],
  'Cold',
  'Cold means low in temperature.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Cold'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'multiple_choice',
  'Which describes "Colorful" objects?',
  ARRAY['Dull and gray', 'Having bright or varied colors', 'Dark and black', 'Boring'],
  'Having bright or varied colors',
  'Colorful means having bright or varied colors.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Colorful'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'true_false',
  '"Common" means something rare and unusual.',
  ARRAY['True', 'False'],
  'False',
  'Common means occurring or existing frequently.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Common'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'fill_blank',
  'The _______ instructions made it hard for him to understand what to do.',
  ARRAY['Clear', 'Simple', 'Confusing', 'Obvious'],
  'Confusing',
  'Confusing means making someone bewildered or unclear.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Confusing'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'multiple_choice',
  'Which place would be "Cozy"?',
  ARRAY['Cold and empty', 'Warm and comfortable', 'Hot and noisy', 'Dark and damp'],
  'Warm and comfortable',
  'Cozy means warm and comfortable.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Cozy'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'true_false',
  'His crazy idea was actually very boring.',
  ARRAY['True', 'False'],
  'False',
  'Crazy ideas are wild, unconventional, and exciting, not boring.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Crazy'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'fill_blank',
  'It is _______ to hurt animals for fun.',
  ARRAY['Kind', 'Cruel', 'Good', 'Nice'],
  'Cruel',
  'Cruel means causing pain or suffering intentionally.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Cruel'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'multiple_choice',
  'A "Curious" child would likely:',
  ARRAY['Ignore new things', 'Ask many questions', 'Refuse to learn', 'Sit quietly'],
  'Ask many questions',
  'Curious means eager to know or learn something.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Curious'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'true_false',
  'A "Dark" room has plenty of light.',
  ARRAY['True', 'False'],
  'False',
  'Dark means absence of light.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Dark'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'fill_blank',
  'She was born _______ and uses sign language to communicate.',
  ARRAY['Blind', 'Deaf', 'Paralyzed', 'Mute'],
  'Deaf',
  'Deaf means unable to hear.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Deaf'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'multiple_choice',
  'What does "Dear" mean in the phrase "dear friend"?',
  ARRAY['Far away', 'Beloved or precious', 'New', 'Strange'],
  'Beloved or precious',
  'Dear means beloved or precious.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Dear'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'true_false',
  'A "Deep" well is very shallow.',
  ARRAY['True', 'False'],
  'False',
  'Deep means extending far from top to bottom.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Deep'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'fill_blank',
  'Glass is very _______ and can break easily.',
  ARRAY['Strong', 'Delicate', 'Hard', 'Thick'],
  'Delicate',
  'Delicate means easily damaged or hurt.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Delicate'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'multiple_choice',
  'What shows someone is "Delighted"?',
  ARRAY['A sad expression', 'A happy smile', 'Tears', 'Anger'],
  'A happy smile',
  'Delighted means feeling great pleasure.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Delighted'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'true_false',
  'Children are "Dependent" on parents for support.',
  ARRAY['True', 'False'],
  'True',
  'Dependent means relying on someone or something.',
  'Intermediate',
  id
FROM vocabulary WHERE word = 'Dependent'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'fill_blank',
  'Each person has _______ opinions and preferences.',
  ARRAY['Same', 'Different', 'Identical', 'Similar'],
  'Different',
  'Different means not the same as another.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Different'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'multiple_choice',
  'Which is "Difficult"?',
  ARRAY['Easy math', 'Advanced physics', 'Simple task', 'Basic lesson'],
  'Advanced physics',
  'Difficult means hard to do or understand.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Difficult'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'true_false',
  '"Dirty" water is clean and safe to drink.',
  ARRAY['True', 'False'],
  'False',
  'Dirty means not clean.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Dirty'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'fill_blank',
  'After the accident, his arm was _______ and he could not use it.',
  ARRAY['Healed', 'Disabled', 'Strong', 'Active'],
  'Disabled',
  'Disabled means unable to function normally.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Disabled'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'multiple_choice',
  'What is a "Disagreeable" smell?',
  ARRAY['Pleasant', 'Unpleasant', 'Fresh', 'Sweet'],
  'Unpleasant',
  'Disagreeable means not to ones liking; unpleasant.',
  'Intermediate',
  id
FROM vocabulary WHERE word = 'Disagreeable'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'true_false',
  'A "Discreet" person tells everyone else''s secrets.',
  ARRAY['True', 'False'],
  'False',
  'Discreet means careful and tactful, keeping secrets.',
  'Intermediate',
  id
FROM vocabulary WHERE word = 'Discreet'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'fill_blank',
  'The _______ mountains could be seen from the city.',
  ARRAY['Near', 'Distant', 'Close', 'Adjacent'],
  'Distant',
  'Distant means far away in space or time.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Distant'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'multiple_choice',
  'What shows someone is "Distraught"?',
  ARRAY['Calm and peaceful', 'Deeply upset and agitated', 'Happy and joyful', 'Bored'],
  'Deeply upset and agitated',
  'Distraught means deeply upset and agitated.',
  'Advanced',
  id
FROM vocabulary WHERE word = 'Distraught'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'true_false',
  'A "Diverse" team has people from different backgrounds.',
  ARRAY['True', 'False'],
  'True',
  'Diverse means showing great variety.',
  'Intermediate',
  id
FROM vocabulary WHERE word = 'Diverse'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'fill_blank',
  'The _______ painting was not very attractive.',
  ARRAY['Bright', 'Dull', 'Vivid', 'Colorful'],
  'Dull',
  'Dull means not bright or shiny.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Dull'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'multiple_choice',
  'A "Dynamic" leader is:',
  ARRAY['Lazy', 'Inactive', 'Energetic and effective', 'Quiet'],
  'Energetic and effective',
  'Dynamic means characterized by energy and effective action.',
  'Intermediate',
  id
FROM vocabulary WHERE word = 'Dynamic'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'true_false',
  'An "Eager" student wants to learn.',
  ARRAY['True', 'False'],
  'True',
  'Eager means keen to do something.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Eager'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'fill_blank',
  'The _______ morning shift starts at 6 AM.',
  ARRAY['Late', 'Early', 'Evening', 'Night'],
  'Early',
  'Early means before the expected or planned time.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Early'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'multiple_choice',
  'Which task is "Easy"?',
  ARRAY['Rocket science', 'Building a bridge', 'Tying shoelaces', 'Complex calculations'],
  'Tying shoelaces',
  'Easy means not difficult.',
  'Beginner',
  id
FROM vocabulary WHERE word = 'Easy'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'true_false',
  '"Economic" refers to money and finances.',
  ARRAY['True', 'False'],
  'True',
  'Economic means relating to economy or money.',
  'Intermediate',
  id
FROM vocabulary WHERE word = 'Economic'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'fill_blank',
  'An _______ car uses less fuel and saves money.',
  ARRAY['Expensive', 'Economical', 'Fast', 'Large'],
  'Economical',
  'Economical means using money or resources carefully.',
  'Intermediate',
  id
FROM vocabulary WHERE word = 'Economical'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'multiple_choice',
  'Which is "Edible"?',
  ARRAY['Plastic', 'Glass', 'Fruit', 'Metal'],
  'Fruit',
  'Edible means suitable to eat.',
  'Intermediate',
  id
FROM vocabulary WHERE word = 'Edible'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'true_false',
  'An "Educated" person has received formal education.',
  ARRAY['True', 'False'],
  'True',
  'Educated means having received formal education.',
  'Intermediate',
  id
FROM vocabulary WHERE word = 'Educated'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'fill_blank',
  'The _______ medicine cured the patient quickly.',
  ARRAY['Ineffective', 'Effective', 'Useless', 'Weak'],
  'Effective',
  'Effective means successful in producing results.',
  'Intermediate',
  id
FROM vocabulary WHERE word = 'Effective'
LIMIT 1;

INSERT INTO practice_questions (type, question, options, correct_answer, explanation, level, vocabulary_id)
SELECT 'multiple_choice',
  'An "Efficient" system is:',
  ARRAY['Wasteful', 'Slow', 'Achieving maximum productivity', 'Ineffective'],
  'Achieving maximum productivity',
  'Efficient means achieving maximum productivity.',
  'Intermediate',
  id
FROM vocabulary WHERE word = 'Efficient'
LIMIT 1;

-- ============================================================================
-- 14. ALTER TABLE TO ADD UPDATED_AT TRIGGER (Optional but Recommended)
-- ============================================================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger for users table
CREATE TRIGGER users_updated_at BEFORE UPDATE ON users
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Trigger for vocabulary table
CREATE TRIGGER vocabulary_updated_at BEFORE UPDATE ON vocabulary
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Trigger for practice_questions table
CREATE TRIGGER practice_questions_updated_at BEFORE UPDATE ON practice_questions
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Trigger for user_progress table
CREATE TRIGGER user_progress_updated_at BEFORE UPDATE ON user_progress
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Trigger for daily_streaks table
CREATE TRIGGER daily_streaks_updated_at BEFORE UPDATE ON daily_streaks
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- 15. VERIFICATION QUERIES
-- ============================================================================

-- Check all tables created
-- SELECT table_name FROM information_schema.tables WHERE table_schema = 'public';

-- Check vocabulary count
-- SELECT COUNT(*) as vocabulary_count FROM vocabulary;

-- Check practice questions count
-- SELECT COUNT(*) as question_count FROM practice_questions;

-- Check RLS policies
-- SELECT schemaname, tablename, policyname FROM pg_policies;

-- ============================================================================
-- END OF SETUP SCRIPT
-- ============================================================================
