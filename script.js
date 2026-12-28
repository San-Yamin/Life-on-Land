"use strict";
const data = window.FOREST_DATA;
const $ = id => document.getElementById(id);
const region = $("region"), year = $("year");
const format = (value, max = 1) => Number(value).toLocaleString("en-US", {maximumFractionDigits:max});
const sum = (rows, key) => rows.reduce((total, row) => total + row[key], 0);
const mean = (rows, key) => rows.length ? sum(rows,key) / rows.length : null;
const set = (id, value) => { $(id).textContent = value; };
const signed = value => (value > 0 ? "+" : "") + format(value,2);
const el = (tag, className, text) => {
  const node = document.createElement(tag);
  if (className) node.className = className;
  if (text !== undefined) node.textContent = text;
  return node;
};
data.forests.forEach(f => {
  const option = el("option", "", f.region);
  option.value = String(f.id);
  region.append(option);
});
function render() {
  const y = Number(year.value);
  const inRegion = row => region.value === "all" || row.id === Number(region.value);
  const chosen = row => inRegion(row) && row.year === y;
  const cover = data.cover.filter(chosen), carbon = data.carbon.filter(chosen);
  const climate = data.climate.filter(chosen), species = data.biodiversity.filter(chosen);
  const loss = sum(cover,"loss"), gain = sum(cover,"gain"), net = gain-loss;
  set("loss",format(loss,2)); set("gain",format(gain,2)); set("net",signed(net));
  $("net").className = net < 0 ? "negative" : "positive";
  set("temp",climate.length ? format(mean(climate,"temperature"))+" °C" : "N/A");
  set("carbon",carbon.length ? format(sum(carbon,"carbon"),2) : "N/A");
  set("emissions",carbon.length ? format(sum(carbon,"emitted"),2) : "N/A");
  set("species",species.length ? format(new Set(species.map(r=>r.species)).size) : "N/A");
  set("rainfall",climate.length ? format(mean(climate,"rainfall")) : "N/A");
  set("biodiversity-note",species.length ? "Unique species names in the 2023 sample records." : "Biodiversity records are available for 2023 only.");
  const series = [2022,2023,2024].map(yr => {
    const rows = data.cover.filter(r => inRegion(r) && r.year === yr);
    return {year:yr,loss:sum(rows,"loss"),gain:sum(rows,"gain")};
  });
  const maximum = Math.max(1,...series.flatMap(r=>[r.loss,r.gain]));
  const chart = $("chart");
  chart.replaceChildren();
  chart.setAttribute("aria-label",series.map(r=>r.year+": loss "+format(r.loss,2)+" hectares, restoration "+format(r.gain,2)+" hectares").join(". "));
  series.forEach(r=>{
    const row = el("div","chart-row"+(r.year===y?" selected":""));
    row.append(el("span","chart-year",r.year));
    const pair = el("div","chart-pair");
    for(const type of ["loss","gain"]){
      const track=el("div","bar-track"), bg=el("div","bar-bg"), bar=el("div","bar "+type);
      bar.style.width=(r[type]/maximum*100)+"%";
      bg.append(bar); track.append(bg,el("span","bar-value",format(r[type],2)));pair.append(track);
    }
    row.append(pair);chart.append(row);
  });
  const body = $("forest-rows");body.replaceChildren();
  cover.forEach(r=>{
    const f=data.forests.find(v=>v.id===r.id), tr=el("tr"), name=el("td");
    name.append(el("strong","",f.name),el("small","",f.region));tr.append(name);
    tr.append(el("td","type",f.type),el("td","num",format(r.loss,2)),el("td","num",format(r.gain,2)));
    tr.append(el("td","num "+(r.gain-r.loss<0?"negative":"positive"),signed(r.gain-r.loss)));body.append(tr);
  });
  set("table-year",y);set("record-count",cover.length+" "+(cover.length===1?"record":"records"));
}
region.addEventListener("change",render);year.addEventListener("change",render);render();
const toggle = document.querySelector(".menu-toggle"), nav = $("nav-links");
const closeMenu = () => {nav.classList.remove("active");toggle.setAttribute("aria-expanded","false");toggle.setAttribute("aria-label","Open navigation");};
toggle.addEventListener("click",()=>{
  if(nav.classList.contains("active")) closeMenu();
  else {nav.classList.add("active");toggle.setAttribute("aria-expanded","true");toggle.setAttribute("aria-label","Close navigation");}
});
nav.querySelectorAll("a").forEach(link=>link.addEventListener("click",closeMenu));
document.addEventListener("keydown",event=>{if(event.key==="Escape" && nav.classList.contains("active")){closeMenu();toggle.focus();}});
window.matchMedia("(min-width: 801px)").addEventListener("change",closeMenu);
document.querySelectorAll(".copy").forEach(button=>button.addEventListener("click",async()=>{
  const source=$(button.dataset.copy);
  try{
    await navigator.clipboard.writeText(source.textContent);
    button.textContent="Copied";
  }catch{
    const range=document.createRange();range.selectNodeContents(source);
    const selection=window.getSelection();selection.removeAllRanges();selection.addRange(range);
    button.textContent="Select & copy";
  }
  window.setTimeout(()=>button.textContent="Copy",1800);
}));
