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

# Create slots
locations = ["Main Rink", "North Arena", "Practice Ice", "South Rink"]
slots = []

locations.each_with_index do |location, i|
  slot = Slot.create!(
    trainer: [trainer1, trainer2].sample,
    start_time: (i+1).days.from_now.change(hour: 18, min: 0),
    end_time: (i+1).days.from_now.change(hour: 20, min: 0),
    location: location,
    capacity: [8, 10, 12].sample,
    description: [
      "Power skating drills and puck handling practice. Focus on edge work and quick transitions. All skill levels welcome!",
      "Advanced shooting techniques and game situations. Work on accuracy and quick release.",
      "Defensive positioning and stick work. Learn to read plays and improve gap control.",
      "Beginner-friendly session focusing on basic skating and puck control fundamentals."
    ].sample,
    status: "open"
  )
  slots << slot
end

# Create some bookings
slots.each do |slot|
  # Book 2-4 random skaters per slot
  booked_skaters = skaters.sample(rand(2..4))
  booked_skaters.each do |skater|
    Booking.create!(
      user: skater,
      slot: slot,
      status: "confirmed"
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
