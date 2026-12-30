// Chrome on a dedicated test runner. No instrumentation on an ordinary visit.
const {chromium} = require('playwright-core');
const fs = require('node:fs'), path = require('node:path');
const [base, dir] = process.argv.slice(2);
const report = {version: process.env.GITHUB_SHA, url: base, phases: [], errors: []};
fs.mkdirSync(dir, {recursive:true});
const record = (name, data) => {
  report[name] = data;
  console.log('RESULT', name, JSON.stringify(data));
  save();
};
function save(){fs.writeFileSync(path.join(dir,'measurements.json'), JSON.stringify(report,null,2));}
const sleep = n=>new Promise(r=>setTimeout(r,n));
(async()=>{
  const browser = await chromium.launch({headless:true, executablePath:process.env.CHROME_BIN,
    args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--disable-dev-shm-usage']});
  const phone=process.argv.includes('--phone');
  const page = await browser.newPage(phone
    ? {viewport:{width:390,height:844},deviceScaleFactor:2,hasTouch:true,isMobile:true}
    : {viewport:{width:1280,height:720},deviceScaleFactor:1});
  page.setDefaultTimeout(90000);
  function log(msg){
    fs.appendFileSync(path.join(dir,'browser.log'),msg+'\n');
    if(/SCRIPT ERROR|ERROR:|fatal|Uncaught|RuntimeError|context lost|PAGEERROR|failed to compile|Out of memory/i.test(msg)){
      if(report.errors.length<30) report.errors.push(msg.slice(0,350));
      if(report.errors.length<=12) console.error(msg.slice(0,550));
    }else if(/Godot Engine|WebGL API|OpenGL API|WebAssembly|^warning/.test(msg)) console.log(msg.slice(0,300));
  }
  page.on('console',e=>log(e.type()+' '+e.text()));
  page.on('pageerror',e=>log('PAGEERROR '+String(e)));
  page.on('dialog',async dlg=>{log('PAGEERROR dialog '+dlg.message());await dlg.dismiss();});
  page.on('crash',()=>log('PAGEERROR tab crashed'));
  page.on('requestfailed',e=>log('ERROR: '+e.url()+' '+e.failure().errorText));
  page.on('response',r=>{if(r.status()>=400)log('HTTP '+r.status()+' '+r.url());});
  const shot=async label=>{
    console.log(new Date().toISOString(),label);
    if(phone || process.argv.includes('--play')){
      const cdp=await page.context().newCDPSession(page);
      const image=await cdp.send('Page.captureScreenshot',{format:'png',fromSurface:true});
      fs.writeFileSync(path.join(dir,label+'.png'),Buffer.from(image.data,'base64'));
      await cdp.detach();
      return;
    }
    await page.screenshot({path:path.join(dir,label+'.png'),timeout:65000});
  };
  const get=()=>page.evaluate(()=>JSON.parse(window.flevoProbe));
  const waitFor=async (test,arg,timeout=90000)=>{const h=await page.waitForFunction(test,arg,{timeout});await h.dispose();};
  const frames=async n=>{const s=await get();await waitFor(f=>JSON.parse(window.flevoProbe).frame>=f,s.frame+n);};
  const phase = async (name, action, seconds=3)=>{
    console.log(new Date().toISOString(),name);
    const before=await get();
    const start=await page.evaluate(()=>{window.samples=[];return performance.now();});
    await action(before);
    const elapsed=await page.evaluate(t=>performance.now()-t,start);
    if(elapsed<seconds*1000)await sleep(seconds*1000-elapsed);
    await frames(3);
    const data=await page.evaluate(()=>window.samples);
    const s=await get();
    const dt=data.slice(1).map((t,i)=>t-data[i]);
    const sorted=dt.slice().sort((a,b)=>a-b);
    const result={name,startYear:before.year,endYear:s.year,frames:data.length,
      duration_ms:Math.round(data.at(-1)-data[0]),fps:+(1000*dt.length/(data.at(-1)-data[0])).toFixed(2),
      p95_ms:Math.round(sorted[Math.ceil(.95*dt.length)-1]),longest_ms:Math.round(sorted.at(-1)),
      bearing:[before.bearing,s.bearing],slider:[before.slider.value,s.slider.value],board:s.board,detail:s.detail};
    report.phases.push(result);save();console.log('PHASE',JSON.stringify(result));
    return s;
  };
  try {
    record('browser',browser.version());
    await page.addInitScript(()=>{
      window.samples=[];
      window.first=null;
      window.dateChecks={frames:0,differences:0};
      let probe;
      Object.defineProperty(window,'flevoProbe',{configurable:true,get(){return probe;},set(v){
        probe=v;
        if(v && window.flevoControls?.active){
          const s=JSON.parse(v);
          if(s.moving){
            window.dateChecks.frames++;
            if(s.stamp!==document.querySelector('#stamp').textContent)window.dateChecks.differences++;
          }
        }
        if(v){const t=performance.now();window.first??=t;window.samples.push(t);}
      }});
      document.addEventListener('webglcontextlost',()=>console.error('context lost'),true);
      window.longTasks=[];
      new PerformanceObserver(list=>{for(const e of list.getEntries())window.longTasks.push([Math.round(e.startTime),Math.round(e.duration)]);}).observe({type:'longtask'});
    });
    await page.goto(base+'?probe=1',{waitUntil:'domcontentloaded'});
    await waitFor(()=>!!window.flevoProbe,null,270000);
    record('startup',await page.evaluate(()=>{
      const c=document.querySelector('canvas'), g=c.getContext('webgl2'), ext=g.getExtension('WEBGL_debug_renderer_info');
      return {ready_ms:Math.round(first),canvas:[c.width,c.height],gl:g.getParameter(g.VERSION),
        renderer:g.getParameter(ext?ext.UNMASKED_RENDERER_WEBGL:g.RENDERER),maxTexture:g.getParameter(g.MAX_TEXTURE_SIZE),
        samplers:[g.MAX_TEXTURE_IMAGE_UNITS,g.MAX_VERTEX_TEXTURE_IMAGE_UNITS,g.MAX_COMBINED_TEXTURE_IMAGE_UNITS].map(k=>g.getParameter(k)),
        floatFiltering:!!g.getExtension('OES_texture_float_linear'),resources:performance.getEntriesByType('resource').filter(e=>/\.(pck|wasm|js|bin)$/.test(e.name)).map(e=>[e.name.split('/').pop(),e.transferSize,Math.round(e.responseEnd)]),
        largestTask_ms:Math.max(0,...longTasks.map(t=>t[1]))};
    }));
    const initial=await get();record('opening',initial);
    await shot('01-ice');
    if(phone || process.argv.includes('--play')){
      const click=rect=>page.mouse.click(rect.x+rect.w/2,rect.y+rect.h/2);
      let targets;
      const tap=rect=>page.touchscreen.tap(rect.x+rect.width/2,rect.y+rect.height/2);
      // The transport stays in the same place. Reuse its measured position
      // so a busy WebGL frame cannot delay the next tap for a layout query.
      const play=()=>phone?tap(targets[1]):click(initial.play);
      const playing=on=>waitFor(v=>{
        const s=JSON.parse(window.flevoProbe);
        const label=v?'Pauze':'Afspelen';
        return !s.atlas && s.moving===v && s.label===label &&
          (!window.flevoControls.active || document.querySelector('#start').textContent===label);
      },on);
      const layout=async name=>{
        const rects=await page.evaluate(()=>['canvas','start','back'].map(id=>{
          const {x,y,width,height,bottom,right}=document.getElementById(id).getBoundingClientRect();
          return {x,y,width,height,bottom,right};
        }));
        targets=rects;
        record(name,rects);
        const [canvas,...buttons]=rects, screen=page.viewportSize();
        if(!canvas.width || !canvas.height || buttons.some(b=>b.height<44 || b.y<canvas.bottom-1 ||
              b.bottom>screen.height+1 || b.right>screen.width+1))throw Error('Touch controls outside safe layout');
      };
      if(phone)await layout('portrait');
      await play();
      await playing(true);
      await waitFor(y=>JSON.parse(window.flevoProbe).year>y,initial.year);
      record('running',await get());
      await play();
      await playing(false);
      if(phone){
        await page.setViewportSize({width:844,height:390});
        await frames(3);
        await layout('landscape');
        await shot('03-landscape');
        await play();
        await playing(true);
        await play();
        await playing(false);
        const dates=await page.evaluate(()=>window.dateChecks);
        record('dates',dates);
        if(!dates.frames || dates.differences)throw Error('Date on the touch bar differs from Godot');
        await tap(targets[2]);
      }else{
        await page.evaluate(()=>{window.flevoYear=1570;});
        await waitFor(()=>JSON.parse(window.flevoProbe).year===1570);
        await click((await get()).openMaps);
        await waitFor(()=>JSON.parse(window.flevoProbe).atlas);
        await frames(2);
        const archive=await get();record('maps',archive);
        await shot('03-kaarten');
        await click(archive.back);
        await waitFor(()=>{const s=JSON.parse(window.flevoProbe);return !s.atlas&&s.year===1570;});
        record('returned',await get());
        await click((await get()).openMaps);
        await waitFor(()=>JSON.parse(window.flevoProbe).atlas);
        await frames(2);
        await click(archive.play);
        await playing(true);
        await play();
        await playing(false);
        await click((await get()).home);
      }
      await waitFor(y=>{const s=JSON.parse(window.flevoProbe);return !s.atlas&&!s.moving&&s.year===y&&s.slider.value===0;},initial.year);
      record('home',await get());
      if(report.errors.length)process.exitCode=1;
      return;
    }
    if(process.argv.includes('--atlas')){
      const click = rect => page.mouse.click(rect.x+rect.w/2,rect.y+rect.h/2);
      await page.evaluate(()=>{window.flevoYear=1570;});
      await waitFor(()=>JSON.parse(window.flevoProbe).year===1570);
      await click((await get()).home);
      await waitFor(()=>{const s=JSON.parse(window.flevoProbe);return !s.atlas && s.slider.value===0;});
      const home=await get();
      record('home',home);
      if(home.year!==initial.year || home.moving || home.bearing!==0 || home.board)
        throw Error('Atlas did not reset the landscape and pause at the first year');
      await click(home.openMaps);
      await waitFor(()=>JSON.parse(window.flevoProbe).atlas);
      await frames(2);
      const atlas=await get();
      record('atlas',atlas);
      await shot('02-atlas');
      await click(atlas.back);
      await waitFor(()=>!JSON.parse(window.flevoProbe).atlas);
      const restored=await get();
      record('returned', restored);
      if(restored.year!==initial.year || !atlas.back.visible || atlas.backLabel!=='Terug naar 3D')
        throw Error('Atlas did not return to the opening date');
      // End belongs to the focused time slider. The return button has focus
      // here, so use the same explicit year selection as the historical shots.
      await page.evaluate(y=>{window.flevoYear=y;},restored.modern);
      await waitFor(()=>{const s=JSON.parse(window.flevoProbe);return s.year===s.modern&&s.board;},null,180000);
      record('present',await get());
      // Record four timestamps independently of the cost of a screenshot.
      const times=await page.evaluate(()=>new Promise(resolve=>{
        const samples=[];
        const old=Object.getOwnPropertyDescriptor(window,'flevoProbe');
        Object.defineProperty(window,'flevoProbe',{...old,set(v){
          old.set(v);
          samples.push(performance.now());
          if(samples.length===4){Object.defineProperty(window,'flevoProbe',old);resolve(samples);}
        }});
      }));
      const intervals=times.slice(1).map((t,i)=>Math.round(t-times[i]));
      record('presentTiming',{intervals_ms:intervals,fps:+(3000/(times[3]-times[0])).toFixed(3)});
      // Read the composited frame without pausing for a web font layout.
      const cdp=await page.context().newCDPSession(page);
      const image=await cdp.send('Page.captureScreenshot',{format:'png',fromSurface:true});
      fs.writeFileSync(path.join(dir,'06-urk.png'),Buffer.from(image.data,'base64'));
      await cdp.detach();
      if(report.errors.length)process.exitCode=1;
      return;
    }
    await phase('opening-still',async()=>{},5);
    const drag=async(s,slider)=>{
      const a=slider?s.slider:s.map, y=Math.round(a.y+a.h*.5);
      const x=slider?a.x+a.w*.08:a.x+a.w*.37;
      const to=slider?a.x+a.w*.65:a.x+a.w*.64;
      await page.mouse.move(x,y);await page.mouse.down();
      try{for(let i=1;i<=6;i++){await page.mouse.move(x+(to-x)*i/6,y);await sleep(230);}}
      finally{await page.mouse.up();}
    };
    const orbit=await phase('regional-camera',s=>drag(s,false));
    const scrub=await phase('time-slider',s=>drag(s,true));
    const dates=[[-5769,'02-holocene'],[1570,'03-kerk'],[1832,'04-island'],[1942,'05-polder']];
    for(const [year,label] of dates){
      const start=await page.evaluate(y=>{window.flevoYear=y;return performance.now();},year);
      await waitFor(()=>window.flevoYear===null);
      await frames(2);
      const state=await get();
      report[label]={requested:year,year:state.year,board:state.board,
        settle_ms:Math.round(await page.evaluate(t=>performance.now()-t,start))};
      console.log('DATE',label,JSON.stringify(report[label]));save();
      await shot(label);
    }
    await page.keyboard.press('End');await frames(3);
    const present=await get();record('present',present);await shot('06-urk');
    await phase('present-still',async()=>{},5);
    const turn=await phase('present-camera',s=>drag(s,false));
    await shot('07-orbit');
    await page.keyboard.press('b');await frames(3);
    const detail=await get();record('roofDetail',detail.detail);await shot('08-roofs');
    await page.keyboard.press('b');await frames(3);
    await page.keyboard.press('Home');await frames(3);
    const end=await get();
    record('checks',{orbit:orbit.bearing!==initial.bearing,slider:scrub.year!==orbit.year,
      present:present.year===present.modern&&present.board,buildings:present.kern>6000&&present.panden>1500,
      localOrbit:turn.bearing!==present.bearing,roofToggle:detail.detail!==present.detail,
      home:end.year===initial.year,context:await page.evaluate(()=>!document.querySelector('canvas').getContext('webgl2').isContextLost())});
    if(report.errors.length||Object.values(report.checks).some(v=>!v))process.exitCode=1;
  }catch(e){
    report.failure=String(e);console.error(report.failure);save();process.exitCode=1;
    try{await shot('failure');}catch{}
  }finally{
    save();await browser.close();
  }
})().catch(e=>{console.error(e);process.exit(1);});
