# Clean existing data
User.destroy_all
Slot.destroy_all
Booking.destroy_all
Message.destroy_all

# Create trainers
trainer1 = User.create!(
  email_address: "coach@test.com",
  password: "password123",
  password_confirmation: "password123",
  name: "Coach Mike Thompson",
  role: "trainer"
)

trainer2 = User.create!(
  email_address: "sarah@test.com",
  password: "password123",
  password_confirmation: "password123",
  name: "Sarah Williams",
  role: "trainer"
)

# Create skaters
skaters = []
5.times do |i|
  skaters << User.create!(
    email_address: "skater#{i+1}@test.com",
    password: "password123",
    password_confirmation: "password123",
    name: "Skater #{i+1}",
    role: "skater"
  )
end

# Create slots with realistic ice arena locations and travel times
ice_arenas = [
  { name: "Maple Leaf Gardens", travel_time: 15, address: "60 Carlton St, Toronto" },
  { name: "Scotiabank Arena", travel_time: 20, address: "40 Bay St, Toronto" },
  { name: "North York Arena", travel_time: 25, address: "5100 Yonge St, North York" },
  { name: "Etobicoke Olympium", travel_time: 30, address: "590 Rathburn Rd, Etobicoke" },
  { name: "MasterCard Centre", travel_time: 35, address: "400 Kipling Ave, Etobicoke" },
  { name: "Vaughan Sports Village", travel_time: 40, address: "8301 Islington Ave, Woodbridge" },
  { name: "Markham Centennial", travel_time: 45, address: "8600 McCowan Rd, Markham" },
  { name: "Richmond Hill Arena", travel_time: 50, address: "1300 Elgin Mills Rd E, Richmond Hill" }
]

slots = []

# Create slots for the next 2 weeks
(0..13).each do |day_offset|
  # Create 2-4 sessions per day
  sessions_per_day = rand(2..4)
  
  sessions_per_day.times do |session_num|
    arena = ice_arenas.sample
    start_hour = [16, 18, 19, 20].sample
    start_minute = [0, 15, 30, 45].sample
    
    slot = Slot.create!(
      trainer: [trainer1, trainer2].sample,
      start_time: day_offset.days.from_now.change(hour: start_hour, min: start_minute),
      end_time: day_offset.days.from_now.change(hour: start_hour + 2, min: start_minute),
      location: arena[:name],
      capacity: [6, 8, 10, 12, 15].sample,
      fee: [25.00, 30.00, 35.00, 40.00, 45.00, 50.00].sample,
      travel_time: arena[:travel_time],
      description: [
        "Power skating drills and puck handling practice. Focus on edge work and quick transitions. All skill levels welcome!",
        "Advanced shooting techniques and game situations. Work on accuracy and quick release.",
        "Defensive positioning and stick work. Learn to read plays and improve gap control.",
        "Beginner-friendly session focusing on basic skating and puck control fundamentals.",
        "Speed and agility training with focus on acceleration and quick direction changes.",
        "Goalie-specific training session with shooting practice and positioning drills.",
        "Team building exercises and small area games to improve hockey sense.",
        "Stick handling and passing drills with emphasis on puck protection."
      ].sample,
      status: "open"
    )
    slots << slot
  end
end

# Create some bookings
slots.each do |slot|
  # Book 2-4 random skaters per slot
  booked_skaters = skaters.sample(rand(2..4))
  booked_skaters.each do |skater|
    Booking.create!(
      user: skater,
      slot: slot,
      status: "approved"
    )
  end
end

# Create some messages
slots.each do |slot|
  # Add some sample messages to each slot
  messages = [
    "Looking forward to tonight's session!",
    "What should I bring for equipment?",
    "Great practice last week, thanks coach!",
    "Any specific drills we'll be working on?",
    "See everyone on the ice!",
    "Don't forget to arrive 15 minutes early for warm-up",
    "Weather looks good for outdoor practice",
    "Remember to bring water bottles"
  ]
  
  # Create 2-5 messages per slot from random participants
  participants = [slot.trainer] + slot.skaters.limit(3)
  
  rand(2..5).times do |i|
    Message.create!(
      user: participants.sample,
      slot: slot,
      body: messages.sample,
      created_at: rand(1..24).hours.ago
    )
  end
end

puts "✅ Seeded #{User.count} users, #{Slot.count} slots, #{Booking.count} bookings, and #{Message.count} messages"
puts "🏒 Trainer login: coach@test.com / password123"
puts "🏒 Trainer login: sarah@test.com / password123"
puts "⛸️  Skater login: skater1@test.com / password123"
puts "⛸️  Skater login: skater2@test.com / password123"
