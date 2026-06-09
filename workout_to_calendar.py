"""
workout_to_calendar.py
======================
Reads your "Workout Split" Apple Note and creates recurring weekly
events in your "Fitness" Apple Calendar — one per workout day.

HOW TO RUN:
    1. Open Terminal
    2. Type:  python3 followed by the full path to this file, then press Enter
       Example:
         python3 "/Users/kripapokhrel/Documents/Claude/Projects/Workout Split Tracker/workout_to_calendar.py"

WHAT YOUR APPLE NOTE SHOULD LOOK LIKE:
------------------------------------------------------------
WORKOUT SPLIT
Monday: Push
Tuesday: Pull
Wednesday: Legs
Thursday: Active Rest
Friday: Push
Saturday: Pull
Sunday: Rest

WORKOUT TIME
6:30 AM

EXERCISES

PUSH DAY
Bench Press | 4x8
Overhead Press | 3x10
Tricep Pushdown | 3x12
FINISHER: Push-ups to failure

PULL DAY
Deadlift | 3x5
Pull-ups | 4x8
Cable Row | 3x12

LEGS DAY
Squat | 4x6
Leg Press | 3x12
ACTIVE REST: Light walk + stretching
------------------------------------------------------------

No extra software needed — Python 3 is already on your Mac.
"""

import subprocess
import re
import tempfile
import os


# ══════════════════════════════════════════════════════════════════
# CONFIGURATION — edit these two lines if your names differ
# ══════════════════════════════════════════════════════════════════

NOTE_NAME = "Workout Split"   # exact name of your Apple Note
CALENDAR_NAME = "Fitness"         # exact name of your Apple Calendar
EVENT_DURATION_MIN = 60                # how long each event lasts (minutes)
WORKOUT_START_TIME = "2:00 PM"        # override: all events start at this time
WORKOUT_END_TIME = "3:00 PM"        # override: all events end at this time


# Days of the week in order — used to schedule events on the right day
DAY_ORDER = ["Monday", "Tuesday", "Wednesday",
             "Thursday", "Friday", "Saturday", "Sunday"]

# Apple Calendar uses Sunday=1 ... Saturday=7
APPLESCRIPT_WEEKDAY = {
    "Sunday": 1, "Monday": 2, "Tuesday": 3, "Wednesday": 4,
    "Thursday": 5, "Friday": 6, "Saturday": 7
}


# ══════════════════════════════════════════════════════════════════
# STEP 1: READ THE NOTE FROM APPLE NOTES
# ══════════════════════════════════════════════════════════════════
#
# subprocess lets Python run a shell command, just like typing it
# in Terminal. Here we use `osascript` (the macOS tool for running
# AppleScript) to ask the Notes app for your note's text.

def read_apple_note(note_name):
    """
    Returns the plain text of an Apple Note by its name.
    Crashes with a clear error message if the note isn't found.
    """

    # This is AppleScript — a language built into macOS for controlling apps.
    # We tell the Notes app to find our note and return its text.
    script = f'''
        tell application "Notes"
            set theNote to first note whose name is "{note_name}"
            return plaintext of theNote
        end tell
    '''

    # Run the AppleScript command.
    # capture_output=True  → capture what it prints instead of showing it
    # text=True            → give us a string, not raw bytes
    result = subprocess.run(
        ["osascript", "-e", script],
        capture_output=True,
        text=True
    )

    # returncode is 0 if the command succeeded, non-zero if it failed.
    if result.returncode != 0:
        raise RuntimeError(
            f"\n❌ Could not read the note '{note_name}' from Apple Notes.\n"
            f"   • Make sure a note with EXACTLY that name exists.\n"
            f"   • You may need to grant Terminal permission to access Notes\n"
            f"     (System Settings → Privacy & Security → Automation).\n"
            f"   AppleScript said: {result.stderr.strip()}"
        )

    return result.stdout.strip()


# ══════════════════════════════════════════════════════════════════
# STEP 2: PARSE THE NOTE INTO USABLE DATA
# ══════════════════════════════════════════════════════════════════
#
# The note has three sections. We read line by line, detect which
# section we're in, and collect data from each section.

def parse_note(text):
    """
    Parses the note and returns three values:
      workout_split  — dict: {"Monday": "Push", "Tuesday": "Pull", ...}
      workout_time   — str:  "6:30 AM"
      exercises      — dict: {"Push": ["Bench Press | 4x8", ...], ...}
    """

    # ── 2a. Split the text into sections ──────────────────────────────────
    # We look for our three section headers and collect the lines under each.

    SECTION_HEADERS = {"WORKOUT SPLIT", "WORKOUT TIME", "EXERCISES"}
    sections = {}          # section_name → list of lines
    current_section = None
    current_lines = []

    for raw_line in text.splitlines():
        line = raw_line.strip()
        if not line:
            continue   # skip blank lines entirely

        if line in SECTION_HEADERS:
            # We hit a new section header — save the previous section first
            if current_section is not None:
                sections[current_section] = current_lines
            current_section = line
            current_lines = []
        else:
            current_lines.append(line)

    # Save the last section (there's no header after it to trigger the save)
    if current_section is not None:
        sections[current_section] = current_lines

    # ── 2b. Parse WORKOUT SPLIT ────────────────────────────────────────────
    # Supports two formats:
    #   "Monday: Push"   — named day
    #   "Day 1: Push"    — numbered day (Day 1 = Monday, Day 2 = Tuesday, …)

    # DAY_ORDER[0] is Monday; Day 1 maps to index 0.
    workout_split = {}
    for line in sections.get("WORKOUT SPLIT", []):
        if ":" not in line:
            continue
        day_raw, split = line.split(":", 1)
        day_raw = day_raw.strip()
        split = split.strip()

        # Check for "Day N" format (case-insensitive)
        day_num_match = re.match(r"^[Dd]ay\s+(\d+)$", day_raw)
        if day_num_match:
            day_index = int(day_num_match.group(1)) - 1   # Day 1 → index 0
            if 0 <= day_index < len(DAY_ORDER):
                day_raw = DAY_ORDER[day_index]
            else:
                continue   # day number out of range — skip

        workout_split[day_raw] = split

    # ── 2c. Parse WORKOUT TIME ─────────────────────────────────────────────
    # Expected: just one line like "6:30 AM"

    workout_time = "6:00 AM"   # fallback default
    time_lines = sections.get("WORKOUT TIME", [])
    if time_lines:
        workout_time = time_lines[0].strip()

    # ── 2d. Parse EXERCISES ────────────────────────────────────────────────
    # Supports two header formats:
    #   ALL CAPS:  "PUSH DAY"
    #   Day-style: "Day 1 — Lower Body A (Glute Focus):"
    #
    # Exercise lines may start with "- " (dash) or have no prefix.
    # We match each header to a known split name by looking for the split
    # value anywhere in the header text (case-insensitive).

    exercises = {}
    current_split = None

    # Build a lookup: lowercase split name → proper split name
    # e.g. {"lower body a": "Lower Body A", "upper body": "Upper Body"}
    split_lookup = {v.lower(): v for v in workout_split.values()}

    # Regex for day-style exercise headers:
    # "Day 1 — Lower Body A (Glute Focus):" or "Day 1 - Lower Body A:"
    day_header_re = re.compile(
        r"^[Dd]ay\s+\d+\s*[—\-–]\s*(.+?)(?:\s*\(.*?\))?\s*:?\s*$")

    for line in sections.get("EXERCISES", []):
        # ── Check for day-style header: "Day N — Split Name (...):" ──────────
        day_match = day_header_re.match(line)
        if day_match:
            header_text = day_match.group(1).strip()
            matched = False
            for keyword, split_name in split_lookup.items():
                if keyword in header_text.lower() or header_text.lower() in keyword:
                    current_split = split_name
                    exercises.setdefault(current_split, [])
                    matched = True
                    break
            if not matched:
                # Fallback: use the full header text to find any partial match
                for keyword, split_name in split_lookup.items():
                    if any(word in header_text.lower() for word in keyword.split()):
                        current_split = split_name
                        exercises.setdefault(current_split, [])
                        break
            continue

        # ── Check for ALL-CAPS header (original format) ───────────────────
        is_allcaps_header = (line == line.upper() and "|" not in line
                             and not line.startswith("FINISHER")
                             and not line.startswith("ACTIVE REST"))
        if is_allcaps_header:
            for keyword, split_name in split_lookup.items():
                if keyword in line.lower():
                    current_split = split_name
                    exercises.setdefault(current_split, [])
                    break
            continue

        # ── Exercise line ─────────────────────────────────────────────────
        if current_split is not None:
            # Strip leading "- " dash prefix if present
            clean_line = re.sub(r"^-\s+", "", line)
            exercises[current_split].append(clean_line)

    return workout_split, workout_time, exercises


# ══════════════════════════════════════════════════════════════════
# STEP 3: FORMAT THE EXERCISE LIST INTO A DESCRIPTION
# ══════════════════════════════════════════════════════════════════
#
# This turns the raw list of exercise lines into a nicely formatted
# string that will appear in the calendar event's Notes/description field.

def build_description(split_name, exercise_lines):
    """
    Takes a split name (e.g. "Push") and its exercise lines and returns
    a formatted string for the calendar event description.

    "Bench Press | 4x8"  →  "* Bench Press - 4x8"
    "FINISHER: Push-ups"  →  "FINISHER: Push-ups"
    """
    if not exercise_lines:
        return split_name.upper()

    out = [split_name.upper(), ""]   # header + blank line

    for line in exercise_lines:
        if line.startswith("FINISHER:"):
            out.append("")            # blank line before finisher
            out.append(line)
        elif line.startswith("ACTIVE REST:"):
            out.append(line)
        elif "|" in line:
            # "Bench Press | 4x8" → "* Bench Press - 4x8"
            name, sets_reps = line.split("|", 1)
            out.append(f"* {name.strip()} - {sets_reps.strip()}")
        else:
            out.append(line)

    return "\n".join(out)


# ══════════════════════════════════════════════════════════════════
# STEP 4: HELPER — CONVERT "6:30 AM" → (6, 30)
# ══════════════════════════════════════════════════════════════════

def parse_time(time_str):
    """
    Converts a time string like "6:30 AM" into a tuple of (hour_24, minute).
    Supports 12-hour (AM/PM) format.
    """
    match = re.match(r"(\d{1,2}):(\d{2})\s*(AM|PM)",
                     time_str.strip(), re.IGNORECASE)
    if not match:
        print(
            f"  ⚠️  Could not parse time '{time_str}'. Defaulting to 6:00 AM.")
        return 6, 0

    hour = int(match.group(1))
    minute = int(match.group(2))
    period = match.group(3).upper()

    if period == "AM":
        if hour == 12:
            hour = 0        # 12 AM = midnight = hour 0
    else:
        if hour != 12:
            hour += 12      # 1 PM = 13, 2 PM = 14, etc.

    return hour, minute


# ══════════════════════════════════════════════════════════════════
# STEP 5: CREATE A CALENDAR EVENT VIA APPLESCRIPT
# ══════════════════════════════════════════════════════════════════
#
# We write the AppleScript to a temporary file (instead of passing it
# inline) because that avoids tricky issues with quotes and newlines
# in shell commands.
#
# The recurrence rule "FREQ=WEEKLY;INTERVAL=1" is a standard iCalendar
# format meaning "repeat every 1 week forever".
#
# The alarm trigger interval of 0 means the notification fires exactly
# at the event start time.

def create_calendar_event(day_name, split_name, description, workout_time):
    """
    Creates one recurring weekly event in Apple Calendar.
    Start/end times are controlled by WORKOUT_START_TIME / WORKOUT_END_TIME.
    The workout_time parameter (from the note) is ignored when those are set.
    """
    hour, minute = parse_time(WORKOUT_START_TIME)
    end_hour, end_minute = parse_time(WORKOUT_END_TIME)
    weekday_num = APPLESCRIPT_WEEKDAY[day_name]

    # ── Sanitise strings for AppleScript ──────────────────────────────────
    # AppleScript strings use double-quotes, so we replace any in the text.
    # We also remove non-ASCII characters to avoid encoding issues.
    def clean(s):
        return (s.replace('"', "'")
                 .encode("ascii", "ignore")
                 .decode("ascii"))

    safe_title = clean(split_name)
    safe_calendar = clean(CALENDAR_NAME)

    # Build the description as AppleScript string concatenation.
    # In AppleScript, a newline is the `return` keyword.
    # So: "line1" & return & "line2" & return & "line3"
    desc_lines = [clean(l) for l in description.split("\n")]
    as_desc = " & return & ".join(f'"{l}"' for l in desc_lines)

    # ── Write the AppleScript to a temp file ──────────────────────────────
    script = f"""tell application "Calendar"
    -- Find the calendar by name
    set theCal to first calendar whose name is "{safe_calendar}"

    -- Build the start date: set to today, then move to the right weekday
    set startDate to current date
    set hours of startDate to {hour}
    set minutes of startDate to {minute}
    set seconds of startDate to 0

    -- Move forward to the next occurrence of our target weekday
    -- AppleScript weekdays: Sunday=1, Monday=2, ..., Saturday=7
    set targetWeekday to {weekday_num}
    set currentWeekday to (weekday of startDate) as integer
    set daysAhead to targetWeekday - currentWeekday
    if daysAhead <= 0 then set daysAhead to daysAhead + 7
    set startDate to startDate + (daysAhead * days)

    -- End date: same day as startDate but at the fixed end time
    set endDate to startDate
    set hours of endDate to {end_hour}
    set minutes of endDate to {end_minute}
    set seconds of endDate to 0

    -- Create the event with weekly recurrence
    set newEvent to make new event at end of events of theCal with properties {{¬
        summary: "{safe_title}", ¬
        start date: startDate, ¬
        end date: endDate, ¬
        recurrence: "FREQ=WEEKLY;INTERVAL=1"¬
    }}

    -- Set the exercise list as the event description
    set description of newEvent to {as_desc}

    -- Add a notification that fires at the event start time (trigger interval: 0)
    make new display alarm at end of display alarms of newEvent ¬
        with properties {{trigger interval: 0}}

end tell
"""

    # Write the script to a temporary file, then run it
    with tempfile.NamedTemporaryFile(mode="w", suffix=".applescript",
                                     delete=False, encoding="utf-8") as f:
        f.write(script)
        tmp_path = f.name

    result = subprocess.run(["osascript", tmp_path],
                            capture_output=True, text=True)
    os.unlink(tmp_path)   # clean up the temp file

    if result.returncode != 0:
        print(f"  ❌ {day_name} ({split_name}): {result.stderr.strip()}")
        print(f"     → Make sure '{CALENDAR_NAME}' exists in Apple Calendar.")
    else:
        print(f"  ✅ {day_name}: {split_name}")


# ══════════════════════════════════════════════════════════════════
# MAIN — this is where the script starts running
# ══════════════════════════════════════════════════════════════════
#
# `if __name__ == "__main__"` means: only run main() if you run this
# file directly (e.g. `python3 workout_to_calendar.py`), not if
# another Python file imports it.

def main():
    print("=" * 52)
    print("  Workout Split → Apple Calendar")
    print("=" * 52)

    # ── Read the note ──────────────────────────────────────────────────────
    print(f"\n📓 Reading '{NOTE_NAME}' from Apple Notes...")
    try:
        note_text = read_apple_note(NOTE_NAME)
    except RuntimeError as e:
        print(e)
        return
    print("   Note found!")

    # ── Parse it ───────────────────────────────────────────────────────────
    print("🔍 Parsing note content...")
    workout_split, workout_time, exercises = parse_note(note_text)

    if not workout_split:
        print("\n❌ No workout days found. Check your note's WORKOUT SPLIT section.")
        print("   Each line should look like:  Monday: Push  or  Day 1: Push")
        return

    # Print a summary so you can verify it was parsed correctly
    print(f"\n   Workout time : {workout_time}")
    print(f"   Calendar     : {CALENDAR_NAME}")
    print(f"   Schedule:")
    for day in DAY_ORDER:
        if day in workout_split:
            split = workout_split[day]
            ex_count = len([l for l in exercises.get(split, []) if "|" in l])
            extra = f" ({ex_count} exercises)" if ex_count else ""
            print(f"     {day:<11} {split}{extra}")

    # ── Ask for confirmation ───────────────────────────────────────────────
    print(
        f"\n   This will create recurring weekly events in your '{CALENDAR_NAME}' calendar.")
    print("   If you've run this before, delete those events first to avoid duplicates.")
    answer = input("\n   Continue? (yes/no): ").strip().lower()
    if answer not in ("yes", "y"):
        print("   Cancelled. No events were created.")
        return

    # ── Create the events ──────────────────────────────────────────────────
    print("\n📆 Creating events...\n")
    for day in DAY_ORDER:
        if day not in workout_split:
            continue

        split_name = workout_split[day]
        exercise_lines = exercises.get(split_name, [])
        description = build_description(split_name, exercise_lines)
        create_calendar_event(day, split_name, description, workout_time)

    print("\n🎉 Done! Open Apple Calendar to see your new recurring events.")
    print("   Each event repeats every week automatically.\n")


if __name__ == "__main__":
    main()
