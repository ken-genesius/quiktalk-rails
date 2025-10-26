# QuikTalk - Real-Time Chat Application

A real-time chat application built with Ruby on Rails, featuring WebSocket support via ActionCable, RESTful API endpoints, and comprehensive test coverage.

## 🚀 Features

- **Real-time messaging** using ActionCable and WebSockets
- **Public and private chat rooms**
- **User authentication** with join/login functionality
- **Profile picture uploads** via Cloudinary integration
- **Image sharing** in messages
- **RESTful API** with comprehensive endpoints
- **Interactive API documentation** with Swagger/OpenAPI 3.0.1
- **Comprehensive test suite** with RSpec

## 🛠️ Tech Stack

- **Ruby** 3.2.7
- **Rails** 7.2.2
- **PostgreSQL** - Database
- **Redis** - ActionCable adapter
- **ActionCable** - WebSocket support for real-time features
- **Cloudinary** - Image upload and storage
- **Turbo Rails** - SPA-like page acceleration
- **Stimulus** - JavaScript framework
- **RSpec** - Testing framework
- **Rswag** - API documentation

## 📋 Prerequisites

- Ruby 3.2.7
- PostgreSQL
- Redis
- Cloudinary account (for image uploads)

## 🔧 Installation

1. Clone the repository:

```bash
git clone <repository-url>
cd quiktalk
```

2. Install dependencies:

```bash
bundle install
```

3. Setup database:

```bash
rails db:create
rails db:migrate
```

4. Configure environment variables:
   Create a `.env` file or set the following environment variables:

- Cloudinary credentials for image uploads
- Redis URL for ActionCable

5. Start the server:

```bash
rails server
```

## 📚 API Documentation

Interactive API documentation is available at `/api-docs` when the server is running.

---

**Made by ken-genesius**

_QuikTalk - Where conversations come alive!_
