## FitMate -AI-Powered Adaptive Fitness Coaching
## The Problem
Most fitness apps on the App Store are subscription-based — and I didn't want to pay for something I knew I could build myself. I have the skills, I know what I want, and I wanted an app tailored exactly to my needs. So I built it.

## The Solution
Workout Split Tracker is a free, native iOS app that puts everything you need in one place:

Input and manage your personal workout structure
Get meal prep ideas with full step-by-step recipes
Track daily water intake
Set and monitor your goals
Calculate your TDEE and track nutrition macros

No subscription. No ads. Just your fitness, your way.
## Features
## Workout Management
Fully editable workout splits — rename days, change schedules, add, delete, or reorder exercises. Import from Apple Notes or build from scratch.
##  Adaptive Workouts
Workout intensity and volume informed by sleep quality, soreness, and real-time heart rate data from your wearables.
## Apple Health Integration
Seamless sync with Apple Health — steps, active calories, resting heart rate, and sleep — with zero extra setup.
## Personalized Nutrition
Daily meal suggestions (Nepali and North Indian vegetarian) tailored to your goals, metabolism, and macro targets. Every suggestion includes a full recipe.
## Daily Check-ins
Smart health tracking with water intake reminders, goal completion, and a weight trendline so you can see your progress over time.

## Getting Started

## Prerequisites
- iOS 16+
- Apple Health app (for wearable sync)
- Basic health profile setup (age, weight, height, activity level)

## Setup
Clone the repo and open iOS App/WorkoutCalendar.xcodeproj in Xcode
Set your development team under Signing & Capabilities
Add the following keys to Info.plist:

NSHealthShareUsageDescription
NSHealthUpdateUsageDescription


Build and run on your device (iOS 16+)
## Tech Stack
- **Frontend:** React Native / Flutter
- **Backend:** Node.js / Python FastAPI
- **AI/ML:** TensorFlow, scikit-learn (workout adaptation)
- **Health Data:** Apple HealthKit API, FHIR standards
- **Database:** PostgreSQL, Redis (caching)
- **Infrastructure:** AWS / GCP
- 
## Project Sturcture

- iOS App/WorkoutCalendar/
├── App/                    # Entry point, model container setup
├── Models/                 # SwiftData models + design system
├── Services/               # HealthKit, Calendar, Notifications, Parser
└── Views/                  # All SwiftUI views (Home, Workouts, Goals, Meals, Profile)

## Why I Built This
There are plenty of fitness apps out there — but most charge $10–$20/month for features that should be free. I built this for myself because I wanted something that fits my exact routine: a Nepali/North Indian vegetarian diet, a custom workout split, and Apple Health integration — without paying a subscription for it.
If it works for me, it might work for you, too.

