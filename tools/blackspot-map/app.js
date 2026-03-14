/**
 * Blackspot Map Visualizer
 *
 * Renders GeoJSON signal data from the signal-logger on a Leaflet map,
 * colour-coded by signal quality. Produces publication-quality visuals
 * for grant applications.
 */

// Centre on regional Victoria.
const map = L.map('map').setView([-37.55, 144.3], 9);

L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
  attribution: '&copy; OpenStreetMap contributors',
  maxZoom: 18,
}).addTo(map);

// Track all loaded layers so we can fit bounds.
const allLayers = L.featureGroup().addTo(map);

// Quality → colour mapping (matches signal_quality.dart).
const QUALITY_COLOURS = {
  good: '#22c55e',
  marginal: '#eab308',
  poor: '#ef4444',
  none: '#1a1a1a',
};

/**
 * Loads a GeoJSON FeatureCollection onto the map.
 */
function loadGeoJson(geojson) {
  const layer = L.geoJSON(geojson, {
    pointToLayer: (feature, latlng) => {
      const props = feature.properties;
      return L.circleMarker(latlng, {
        radius: 6,
        fillColor: props.colour || QUALITY_COLOURS[props.quality] || '#888',
        color: '#fff',
        weight: 1,
        opacity: 0.9,
        fillOpacity: 0.85,
      });
    },
    onEachFeature: (feature, layer) => {
      const p = feature.properties;
      const signal = p.signal_dbm != null ? `${p.signal_dbm} dBm` : 'N/A';
      const speed = p.speed_kmh != null ? `${Math.round(p.speed_kmh)} km/h` : '';

      layer.bindPopup(`
        <strong>${p.act || 'No service'}</strong> · ${signal}<br>
        Quality: <strong>${p.quality}</strong><br>
        Carrier: ${p.carrier || '—'}<br>
        Cell: PCI ${p.pci ?? '—'} / TAC ${p.tac ?? '—'}<br>
        ${speed ? `Speed: ${speed}<br>` : ''}
        <small>${p.timestamp || ''}</small>
      `);
    },
  });

  allLayers.addLayer(layer);
  map.fitBounds(allLayers.getBounds(), { padding: [30, 30] });

  // Update stats panel.
  if (geojson.properties) {
    showStats(geojson.properties);
  }
}

/**
 * Displays summary statistics — the key numbers for grant applications.
 */
function showStats(props) {
  const statsEl = document.getElementById('stats');
  const headlineEl = document.getElementById('headline');
  const barEl = document.getElementById('statBar');
  const contentEl = document.getElementById('statsContent');

  statsEl.style.display = 'block';

  // The headline stat for grant applications.
  const unusable = (parseFloat(props.pctPoor) || 0) + (parseFloat(props.pctNoSignal) || 0);
  headlineEl.textContent = `${unusable.toFixed(0)}% of the corridor has poor or no signal`;

  // Stacked bar chart.
  barEl.innerHTML = [
    { pct: props.pctGood, colour: QUALITY_COLOURS.good },
    { pct: props.pctMarginal, colour: QUALITY_COLOURS.marginal },
    { pct: props.pctPoor, colour: QUALITY_COLOURS.poor },
    { pct: props.pctNoSignal, colour: QUALITY_COLOURS.none },
  ]
    .map(({ pct, colour }) =>
      `<span style="width:${pct}%;background:${colour}"></span>`
    )
    .join('');

  contentEl.innerHTML = `
    <strong>${props.totalPoints}</strong> measurement points<br>
    Good: ${props.pctGood}% · Marginal: ${props.pctMarginal}% ·
    Poor: ${props.pctPoor}% · None: ${props.pctNoSignal}%
  `;
}

// File input handler — load one or more GeoJSON files.
document.getElementById('fileInput').addEventListener('change', (e) => {
  for (const file of e.target.files) {
    const reader = new FileReader();
    reader.onload = (ev) => {
      try {
        const geojson = JSON.parse(ev.target.result);
        loadGeoJson(geojson);
      } catch (err) {
        alert(`Error reading ${file.name}: ${err.message}`);
      }
    };
    reader.readAsText(file);
  }
});

// Also support drag-and-drop onto the map.
const mapEl = document.getElementById('map');
mapEl.addEventListener('dragover', (e) => e.preventDefault());
mapEl.addEventListener('drop', (e) => {
  e.preventDefault();
  for (const file of e.dataTransfer.files) {
    const reader = new FileReader();
    reader.onload = (ev) => {
      try {
        loadGeoJson(JSON.parse(ev.target.result));
      } catch (err) {
        alert(`Error reading ${file.name}: ${err.message}`);
      }
    };
    reader.readAsText(file);
  }
});
