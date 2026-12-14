// Sin este guion la página funciona igual: solo añade el botón de copiar y el conejo en pantallas táctiles.
for (const boton of document.querySelectorAll('.orden button')) {
  if (!navigator.clipboard) break;
  const texto = boton.textContent;
  boton.hidden = false;
  boton.addEventListener('click', async () => {
    try {
      await navigator.clipboard.writeText(boton.parentElement.querySelector('code').textContent);
    } catch {
      return;
    }
    boton.textContent = boton.dataset.hecho;
    setTimeout(() => { boton.textContent = texto; }, 2000);
  });
}

// En táctil, :hover se queda activo tras el toque: «tactil» lo anula para que el conejo vuelva a salir.
const asomo = document.querySelector('.asomo');
asomo?.addEventListener('pointerenter', (e) => {
  asomo.classList.toggle('tactil', e.pointerType !== 'mouse');
});
asomo?.addEventListener('pointerup', (e) => {
  if (e.pointerType === 'mouse') return;
  asomo.classList.add('escondido');
  setTimeout(() => asomo.classList.remove('escondido'), 1100);
});
