import './App.css'
import { StatCounter } from './components/StatCounter'
import { ImpactCalculator } from './components/ImpactCalculator'
import { ContactForm } from './components/ContactForm'

const SERVICES = [
  {
    icon: '🌾',
    title: 'Direct market access',
    body: 'Sell straight to verified buyers and skip the chain of middlemen that erodes your margins.',
  },
  {
    icon: '🚚',
    title: 'Shared logistics',
    body: 'Pooled cold-chain and transport routes get produce to market fresh and on time.',
  },
  {
    icon: '💳',
    title: 'Fair financing',
    body: 'Working-capital advances and crop insurance built for seasonal cash flow.',
  },
  {
    icon: '📈',
    title: 'Price intelligence',
    body: 'Live mandi prices and demand forecasts so you know the best day to sell.',
  },
  {
    icon: '🧑\u200d🌾',
    title: 'Agronomy support',
    body: 'On-call advisors and soil testing to raise both yield and quality.',
  },
  {
    icon: '🤝',
    title: 'Cooperative tools',
    body: 'Manage members, aggregate supply, and negotiate as one strong group.',
  },
]

function App() {
  return (
    <div className="app">
      <header className="nav">
        <div className="container nav-inner">
          <a className="brand" href="#top">
            <span className="brand-mark" aria-hidden>
              🌱
            </span>
            <span className="brand-name">RuralCompany</span>
          </a>
          <nav className="nav-links">
            <a href="#services">Services</a>
            <a href="#impact">Impact</a>
            <a href="#calculator">Estimator</a>
            <a href="#contact">Contact</a>
          </nav>
          <a href="#contact" className="btn btn-primary nav-cta">
            Get started
          </a>
        </div>
      </header>

      <main id="top">
        <section className="hero">
          <div className="container hero-inner">
            <div className="hero-copy">
              <span className="eyebrow">Rooted in rural prosperity</span>
              <h1>
                Better prices and fair growth for the people who feed us.
              </h1>
              <p className="hero-sub">
                RuralCompany connects producers, cooperatives, and buyers on one
                trusted platform — with logistics, financing, and market
                intelligence built in.
              </p>
              <div className="hero-actions">
                <a href="#contact" className="btn btn-primary">
                  Join the network
                </a>
                <a href="#services" className="btn btn-ghost">
                  Explore services
                </a>
              </div>
              <div className="hero-trust">
                Trusted by cooperatives across 12 states
              </div>
            </div>

            <div className="hero-card" aria-hidden>
              <div className="hero-card-row">
                <span>Today's mandi price</span>
                <span className="up">Tomato ▲ 8%</span>
              </div>
              <div className="hero-bars">
                <span style={{ height: '38%' }} />
                <span style={{ height: '54%' }} />
                <span style={{ height: '47%' }} />
                <span style={{ height: '72%' }} />
                <span style={{ height: '61%' }} />
                <span style={{ height: '88%' }} />
                <span style={{ height: '76%' }} />
              </div>
              <div className="hero-card-foot">
                <div>
                  <strong>+23%</strong>
                  <span>avg. earnings uplift</span>
                </div>
                <div>
                  <strong>48h</strong>
                  <span>farm to market</span>
                </div>
              </div>
            </div>
          </div>
        </section>

        <section id="impact" className="section stats-section">
          <div className="container stats-grid">
            <StatCounter value={42000} suffix="+" label="Producers onboarded" />
            <StatCounter value={12} label="States served" />
            <StatCounter value={23} suffix="%" label="Avg. income uplift" />
            <StatCounter value={98} suffix="%" label="On-time deliveries" />
          </div>
        </section>

        <section id="services" className="section">
          <div className="container">
            <div className="section-head">
              <span className="eyebrow">What we do</span>
              <h2>Everything a modern rural business needs</h2>
              <p>
                One platform for the whole journey — from planting decisions to
                getting paid fairly.
              </p>
            </div>
            <div className="cards">
              {SERVICES.map((s) => (
                <article className="card" key={s.title}>
                  <div className="card-icon" aria-hidden>
                    {s.icon}
                  </div>
                  <h3>{s.title}</h3>
                  <p>{s.body}</p>
                </article>
              ))}
            </div>
          </div>
        </section>

        <section id="calculator" className="section calc-section">
          <div className="container calc-layout">
            <div className="section-head">
              <span className="eyebrow">Earnings estimator</span>
              <h2>See what fair access is worth</h2>
              <p>
                Adjust your produce and volume to estimate how much more you
                could keep by selling through our network.
              </p>
            </div>
            <ImpactCalculator />
          </div>
        </section>

        <section id="contact" className="section contact-section">
          <div className="container contact-layout">
            <div className="contact-copy">
              <span className="eyebrow">Let's talk</span>
              <h2>Grow with RuralCompany</h2>
              <p>
                Whether you farm a single acre or represent a thousand-member
                cooperative, we'd love to help you reach more buyers for a
                better price.
              </p>
              <ul className="contact-list">
                <li>No joining fees for producers</li>
                <li>Payouts within 48 hours of sale</li>
                <li>Local-language support, 7 days a week</li>
              </ul>
            </div>
            <ContactForm />
          </div>
        </section>
      </main>

      <footer className="footer">
        <div className="container footer-inner">
          <div className="brand">
            <span className="brand-mark" aria-hidden>
              🌱
            </span>
            <span className="brand-name">RuralCompany</span>
          </div>
          <p className="footer-note">
            © {new Date().getFullYear()} RuralCompany. Growing rural
            livelihoods, together.
          </p>
        </div>
      </footer>
    </div>
  )
}

export default App
