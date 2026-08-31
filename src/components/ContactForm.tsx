import { useState, type FormEvent } from 'react'

interface FormState {
  name: string
  email: string
  role: string
  message: string
}

const EMPTY: FormState = { name: '', email: '', role: 'producer', message: '' }

function isValidEmail(email: string) {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)
}

export function ContactForm() {
  const [form, setForm] = useState<FormState>(EMPTY)
  const [errors, setErrors] = useState<Partial<Record<keyof FormState, string>>>(
    {},
  )
  const [submitted, setSubmitted] = useState(false)

  function update<K extends keyof FormState>(key: K, value: FormState[K]) {
    setForm((f) => ({ ...f, [key]: value }))
  }

  function handleSubmit(e: FormEvent) {
    e.preventDefault()
    const next: Partial<Record<keyof FormState, string>> = {}
    if (!form.name.trim()) next.name = 'Please tell us your name.'
    if (!isValidEmail(form.email)) next.email = 'Enter a valid email address.'
    if (form.message.trim().length < 10)
      next.message = 'A little more detail helps us route your request.'

    setErrors(next)
    if (Object.keys(next).length === 0) {
      setSubmitted(true)
    }
  }

  if (submitted) {
    return (
      <div className="form-success" role="status">
        <div className="form-success-badge">✓</div>
        <h3>Thanks, {form.name.split(' ')[0]}!</h3>
        <p>
          Our team will reach out at <strong>{form.email}</strong> within one
          business day.
        </p>
        <button
          className="btn btn-ghost"
          onClick={() => {
            setForm(EMPTY)
            setSubmitted(false)
          }}
        >
          Send another message
        </button>
      </div>
    )
  }

  return (
    <form className="contact-form" onSubmit={handleSubmit} noValidate>
      <div className="form-grid">
        <label className="field">
          <span>Full name</span>
          <input
            type="text"
            value={form.name}
            placeholder="Asha Devi"
            onChange={(e) => update('name', e.target.value)}
            aria-invalid={Boolean(errors.name)}
          />
          {errors.name && <em className="error">{errors.name}</em>}
        </label>

        <label className="field">
          <span>Email</span>
          <input
            type="email"
            value={form.email}
            placeholder="you@example.com"
            onChange={(e) => update('email', e.target.value)}
            aria-invalid={Boolean(errors.email)}
          />
          {errors.email && <em className="error">{errors.email}</em>}
        </label>
      </div>

      <label className="field">
        <span>I am a…</span>
        <select
          value={form.role}
          onChange={(e) => update('role', e.target.value)}
        >
          <option value="producer">Producer / Farmer</option>
          <option value="cooperative">Cooperative</option>
          <option value="buyer">Buyer / Retailer</option>
          <option value="partner">Partner / NGO</option>
        </select>
      </label>

      <label className="field">
        <span>How can we help?</span>
        <textarea
          rows={4}
          value={form.message}
          placeholder="Tell us about your produce, region, or partnership idea…"
          onChange={(e) => update('message', e.target.value)}
          aria-invalid={Boolean(errors.message)}
        />
        {errors.message && <em className="error">{errors.message}</em>}
      </label>

      <button type="submit" className="btn btn-primary">
        Request a callback
      </button>
    </form>
  )
}
