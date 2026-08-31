import { useMemo, useState } from 'react'

const CROPS = [
  { id: 'grains', label: 'Grains & Cereals', pricePerUnit: 32, unit: 'quintal' },
  { id: 'vegetables', label: 'Vegetables', pricePerUnit: 48, unit: 'quintal' },
  { id: 'fruits', label: 'Fruits', pricePerUnit: 65, unit: 'quintal' },
  { id: 'dairy', label: 'Dairy', pricePerUnit: 41, unit: 'quintal' },
] as const

type CropId = (typeof CROPS)[number]['id']

/**
 * A small interactive estimator that shows how much more a producer can earn
 * by selling through RuralCompany's direct-to-market network (fewer middlemen).
 */
export function ImpactCalculator() {
  const [cropId, setCropId] = useState<CropId>('vegetables')
  const [quantity, setQuantity] = useState(50)

  const crop = CROPS.find((c) => c.id === cropId)!

  const { traditional, withUs, uplift } = useMemo(() => {
    const base = crop.pricePerUnit * quantity
    // Direct-to-market network returns ~23% more to the producer.
    const boosted = base * 1.23
    return {
      traditional: Math.round(base),
      withUs: Math.round(boosted),
      uplift: Math.round(boosted - base),
    }
  }, [crop, quantity])

  return (
    <div className="calc-card">
      <div className="calc-controls">
        <label className="field">
          <span>Produce type</span>
          <select
            value={cropId}
            onChange={(e) => setCropId(e.target.value as CropId)}
          >
            {CROPS.map((c) => (
              <option key={c.id} value={c.id}>
                {c.label}
              </option>
            ))}
          </select>
        </label>

        <label className="field">
          <span>
            Volume: <strong>{quantity}</strong> {crop.unit}
          </span>
          <input
            type="range"
            min={5}
            max={500}
            step={5}
            value={quantity}
            onChange={(e) => setQuantity(Number(e.target.value))}
          />
        </label>
      </div>

      <div className="calc-results">
        <div className="calc-row">
          <span>Traditional buyers</span>
          <span className="calc-amount muted">
            ${traditional.toLocaleString()}
          </span>
        </div>
        <div className="calc-row highlight">
          <span>With RuralCompany</span>
          <span className="calc-amount">${withUs.toLocaleString()}</span>
        </div>
        <div className="calc-uplift">
          You keep{' '}
          <strong>+${uplift.toLocaleString()}</strong> more per harvest
        </div>
      </div>
    </div>
  )
}
