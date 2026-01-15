import React, { useState, useEffect } from 'react';

// VARIANTE 1: CHASE MODE
// Concepto: 4 rivales adelante. Alcánzalos uno a uno.
// Psicología: Aspiración positiva, perseguir la excelencia, cerrar brechas
// Diseño: Minimalista elegante + Barra lateral con niveles
// Colores: Dorado, blanco, negro - premium, aspiracional, unisex

export default function ChaseMode() {
  const [phase, setPhase] = useState('ready');
  const [timeLeft, setTimeLeft] = useState(3);
  const [currentSprint, setCurrentSprint] = useState(1);
  const [isPaused, setIsPaused] = useState(false);
  const [currentSpeed, setCurrentSpeed] = useState(0);
  const [elapsedTime, setElapsedTime] = useState(0);
  
  const [userDistance, setUserDistance] = useState(0);
  const [rivals, setRivals] = useState([
    { id: 'amateur', name: 'AMATEUR', speedMs: 6.5, speedKmh: 23.4, distance: 0, caught: false },
    { id: 'best', name: 'TU MEJOR', speedMs: 7.92, speedKmh: 28.5, distance: 0, caught: false },
    { id: 'pro', name: 'PRO', speedMs: 8.89, speedKmh: 32, distance: 0, caught: false },
    { id: 'elite', name: 'MBAPPÉ', speedMs: 10, speedKmh: 36, distance: 0, caught: false },
  ]);
  const [caughtCount, setCaughtCount] = useState(0);
  const [nextTarget, setNextTarget] = useState(null);

  const totalSprints = 6;
  const sprintDuration = 30;
  const restDuration = 45;
  const headStart = 3;

  const updateNextTarget = () => {
    const uncaught = rivals.filter(r => !r.caught && r.distance > userDistance);
    if (uncaught.length > 0) {
      const nearest = uncaught.reduce((min, r) => 
        (r.distance - userDistance) < (min.distance - userDistance) ? r : min
      );
      setNextTarget(nearest);
    } else {
      setNextTarget(null);
    }
  };

  useEffect(() => {
    if (phase !== 'sprint' || isPaused) return;
    
    const interval = setInterval(() => {
      const progress = elapsedTime / sprintDuration;
      
      let userSpeedMs;
      if (progress < 0.12) {
        userSpeedMs = 2.5 + (progress / 0.12) * 5.5;
      } else if (progress < 0.5) {
        userSpeedMs = 7.6 + Math.random() * 1.6;
      } else {
        userSpeedMs = 8.2 - (progress - 0.5) * 1.5 + Math.random() * 0.5;
      }
      
      setCurrentSpeed(userSpeedMs * 3.6);
      
      const dt = 0.5;
      const newUserDist = userDistance + userSpeedMs * dt;
      setUserDistance(newUserDist);
      
      setRivals(prev => {
        const updated = prev.map(r => ({
          ...r,
          distance: r.distance + r.speedMs * dt,
          caught: r.caught || newUserDist >= r.distance
        }));
        setCaughtCount(updated.filter(r => r.caught).length);
        return updated;
      });
      
      updateNextTarget();
    }, 500);
    
    return () => clearInterval(interval);
  }, [phase, isPaused, elapsedTime, userDistance]);

  useEffect(() => {
    if (isPaused || phase === 'complete') return;
    
    const timer = setInterval(() => {
      if (phase === 'sprint') setElapsedTime(t => t + 1);
      
      setTimeLeft(prev => {
        if (prev <= 1) {
          if (phase === 'ready') {
            setPhase('sprint');
            setElapsedTime(0);
            setUserDistance(0);
            setCaughtCount(0);
            setRivals(prev => prev.map((r, i) => ({ 
              ...r, 
              distance: headStart * (i + 1), 
              caught: false 
            })));
            return sprintDuration;
          } else if (phase === 'sprint') {
            if (currentSprint >= totalSprints) {
              setPhase('complete');
              return 0;
            }
            setPhase('rest');
            return restDuration;
          } else if (phase === 'rest') {
            setCurrentSprint(s => s + 1);
            setPhase('sprint');
            setElapsedTime(0);
            setUserDistance(0);
            setCaughtCount(0);
            setRivals(prev => prev.map((r, i) => ({ 
              ...r, 
              distance: headStart * (i + 1), 
              caught: false 
            })));
            return sprintDuration;
          }
        }
        return prev - 1;
      });
    }, 1000);
    
    return () => clearInterval(timer);
  }, [phase, isPaused, currentSprint]);

  const reset = () => {
    setPhase('ready');
    setTimeLeft(3);
    setCurrentSprint(1);
    setIsPaused(false);
    setCurrentSpeed(0);
    setElapsedTime(0);
    setUserDistance(0);
    setCaughtCount(0);
    setRivals(prev => prev.map((r, i) => ({ 
      ...r, 
      distance: headStart * (i + 1), 
      caught: false 
    })));
  };

  const goldAccent = '#D4AF37';
  const goldLight = '#F4E4BC';

  return (
    <div style={{
      minHeight: '100vh',
      background: '#0a0a0a',
      fontFamily: "'Inter', system-ui, sans-serif",
      display: 'flex',
      justifyContent: 'center',
      alignItems: 'center',
      padding: '20px'
    }}>
      <style>{`
        @import url('https://fonts.googleapis.com/css2?family=Inter:wght@200;300;400;500;600&family=DM+Mono:wght@400;500&display=swap');
        
        @keyframes fadeIn {
          from { opacity: 0; transform: translateY(10px); }
          to { opacity: 1; transform: translateY(0); }
        }
        @keyframes pulse {
          0%, 100% { opacity: 1; }
          50% { opacity: 0.6; }
        }
        @keyframes catchPulse {
          0% { transform: scale(1); }
          50% { transform: scale(1.15); }
          100% { transform: scale(1); }
        }
        @keyframes glow {
          0%, 100% { box-shadow: 0 0 20px rgba(212,175,55,0.2); }
          50% { box-shadow: 0 0 40px rgba(212,175,55,0.4); }
        }
      `}</style>
      
      <div style={{
        width: '375px',
        height: '812px',
        background: caughtCount >= 3 
          ? 'linear-gradient(180deg, #0f0d08 0%, #0a0a0a 50%, #0a0908 100%)'
          : '#0a0a0a',
        borderRadius: '44px',
        overflow: 'hidden',
        position: 'relative',
        boxShadow: caughtCount >= 3 
          ? '0 0 80px rgba(212,175,55,0.15)'
          : '0 30px 60px rgba(0,0,0,0.5)',
        border: '1px solid rgba(255,255,255,0.06)',
        transition: 'all 0.8s ease'
      }}>
        
        <div style={{
          position: 'absolute',
          top: 0,
          left: 0,
          right: 0,
          height: '300px',
          background: 'radial-gradient(ellipse at 50% 0%, rgba(212,175,55,0.03) 0%, transparent 70%)',
          pointerEvents: 'none'
        }}/>

        <div style={{
          height: '50px',
          display: 'flex',
          justifyContent: 'space-between',
          alignItems: 'center',
          padding: '0 28px',
          color: 'rgba(255,255,255,0.35)',
          fontSize: '13px',
          fontWeight: '400'
        }}>
          <span>9:41</span>
          <span style={{ letterSpacing: '4px', fontSize: '10px', color: 'rgba(212,175,55,0.6)', fontWeight: '500' }}>CHASE</span>
          <span style={{ fontSize: '12px' }}>●●●○</span>
        </div>

        <div style={{ height: 'calc(100% - 50px)', display: 'flex', position: 'relative' }}>
          
          {phase === 'sprint' && (
            <div style={{
              position: 'absolute',
              left: '20px',
              top: '20px',
              bottom: '100px',
              width: '3px',
              background: 'rgba(255,255,255,0.06)',
              borderRadius: '2px'
            }}>
              {rivals.map((rival, i) => {
                const segmentHeight = 100 / rivals.length;
                const gap = rival.distance - userDistance;
                return (
                  <div key={rival.id}>
                    <div style={{
                      position: 'absolute',
                      bottom: `${i * segmentHeight}%`,
                      left: 0, right: 0,
                      height: `${segmentHeight}%`,
                      background: rival.caught ? `linear-gradient(to top, ${goldAccent}, ${goldLight})` : 'transparent',
                      transition: 'background 0.3s ease',
                      borderRadius: '2px'
                    }}/>
                    <div style={{
                      position: 'absolute',
                      bottom: `${(i + 1) * segmentHeight - 2}%`,
                      left: '-12px',
                      display: 'flex',
                      alignItems: 'center',
                      gap: '8px'
                    }}>
                      <div style={{
                        width: '24px', height: '24px',
                        borderRadius: '6px',
                        background: rival.caught ? goldAccent : 'rgba(255,255,255,0.05)',
                        border: `1px solid ${rival.caught ? goldAccent : 'rgba(255,255,255,0.1)'}`,
                        display: 'flex', alignItems: 'center', justifyContent: 'center',
                        transition: 'all 0.3s ease',
                        animation: rival.caught ? 'catchPulse 0.4s ease' : 'none'
                      }}>
                        {rival.caught ? (
                          <span style={{ color: '#0a0a0a', fontSize: '12px' }}>✓</span>
                        ) : (
                          <span style={{ fontFamily: "'DM Mono'", fontSize: '8px', color: 'rgba(255,255,255,0.4)' }}>
                            {gap > 0 ? Math.ceil(gap) : '0'}
                          </span>
                        )}
                      </div>
                    </div>
                  </div>
                );
              })}
              <div style={{
                position: 'absolute',
                bottom: `${Math.min(95, (caughtCount / rivals.length) * 100)}%`,
                left: '-5px',
                width: '13px', height: '13px',
                borderRadius: '50%',
                background: '#fff',
                boxShadow: '0 0 15px rgba(255,255,255,0.4)',
                transition: 'bottom 0.5s ease'
              }}/>
            </div>
          )}

          <div style={{ flex: 1, display: 'flex', flexDirection: 'column', paddingLeft: phase === 'sprint' ? '55px' : '0' }}>
          
            {phase === 'ready' && (
              <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', padding: '40px', animation: 'fadeIn 0.8s ease' }}>
                <div style={{ display: 'flex', gap: '10px', marginBottom: '50px' }}>
                  {rivals.map((r, i) => (
                    <div key={r.id} style={{
                      width: '45px', height: '45px', borderRadius: '10px',
                      border: `1px solid rgba(212,175,55,${0.2 + i * 0.15})`,
                      display: 'flex', alignItems: 'center', justifyContent: 'center'
                    }}>
                      <span style={{ fontSize: '8px', color: goldAccent, opacity: 0.4 + i * 0.2, letterSpacing: '0.5px', fontWeight: '500' }}>
                        {r.name.substring(0, 3)}
                      </span>
                    </div>
                  ))}
                </div>
                <p style={{ fontSize: '11px', letterSpacing: '6px', color: 'rgba(255,255,255,0.3)', marginBottom: '25px' }}>4 OBJETIVOS</p>
                <div style={{ fontFamily: "'DM Mono', monospace", fontSize: '160px', fontWeight: '400', color: 'rgba(255,255,255,0.9)', lineHeight: 0.85 }}>{timeLeft}</div>
                <p style={{ fontSize: '12px', letterSpacing: '8px', color: goldAccent, marginTop: '40px', fontWeight: '400', opacity: 0.7 }}>ALCÁNZALOS</p>
              </div>
            )}

            {phase === 'sprint' && (
              <>
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', padding: '15px 25px 15px 0' }}>
                  <span style={{ fontFamily: "'DM Mono'", fontSize: '12px', color: 'rgba(255,255,255,0.3)' }}>{currentSprint}/{totalSprints}</span>
                  <div style={{ display: 'flex', gap: '6px' }}>
                    {rivals.map(r => (
                      <div key={r.id} style={{ width: '8px', height: '8px', borderRadius: '50%', background: r.caught ? goldAccent : 'rgba(255,255,255,0.15)', transition: 'background 0.3s ease' }}/>
                    ))}
                  </div>
                  <span style={{ fontFamily: "'DM Mono'", fontSize: '12px', color: 'rgba(255,255,255,0.3)' }}>{elapsedTime}s</span>
                </div>

                {nextTarget && (
                  <div style={{ margin: '10px 25px 10px 0', padding: '22px', background: 'rgba(255,255,255,0.02)', borderRadius: '18px', border: '1px solid rgba(212,175,55,0.15)' }}>
                    <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                      <div>
                        <p style={{ fontSize: '9px', letterSpacing: '3px', color: 'rgba(212,175,55,0.7)', margin: 0, fontWeight: '500' }}>SIGUIENTE</p>
                        <p style={{ fontSize: '16px', color: 'rgba(255,255,255,0.85)', margin: '6px 0 0', fontWeight: '500', letterSpacing: '2px' }}>{nextTarget.name}</p>
                        <p style={{ fontFamily: "'DM Mono'", fontSize: '11px', color: 'rgba(255,255,255,0.4)', margin: '4px 0 0' }}>{nextTarget.speedKmh} km/h</p>
                      </div>
                      <div style={{ textAlign: 'right' }}>
                        <div style={{ fontFamily: "'DM Mono'", fontSize: '34px', fontWeight: '500', color: '#fff', letterSpacing: '-1px' }}>
                          {Math.max(0, nextTarget.distance - userDistance).toFixed(1)}m
                        </div>
                        <p style={{ fontSize: '9px', letterSpacing: '2px', color: 'rgba(255,255,255,0.35)', margin: '4px 0 0' }}>DISTANCIA</p>
                      </div>
                    </div>
                    <div style={{ marginTop: '18px', height: '2px', background: 'rgba(255,255,255,0.08)', borderRadius: '1px', overflow: 'hidden' }}>
                      <div style={{ height: '100%', width: `${Math.max(0, 100 - ((nextTarget.distance - userDistance) / 15) * 100)}%`, background: `linear-gradient(90deg, ${goldAccent}, ${goldLight})`, borderRadius: '1px', transition: 'width 0.3s ease' }}/>
                    </div>
                  </div>
                )}

                {!nextTarget && caughtCount === 4 && (
                  <div style={{ margin: '10px 25px 10px 0', padding: '25px', background: `linear-gradient(135deg, rgba(212,175,55,0.1), rgba(212,175,55,0.03))`, borderRadius: '18px', border: `1px solid ${goldAccent}40`, textAlign: 'center', animation: 'glow 2s infinite' }}>
                    <span style={{ fontSize: '15px', color: goldAccent, letterSpacing: '4px', fontWeight: '500' }}>✓ TODOS ALCANZADOS</span>
                  </div>
                )}

                <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', paddingRight: '25px' }}>
                  <p style={{ fontSize: '9px', letterSpacing: '5px', color: 'rgba(255,255,255,0.25)', marginBottom: '12px' }}>VELOCIDAD</p>
                  <div style={{ fontFamily: "'DM Mono', monospace", fontSize: '95px', fontWeight: '400', color: caughtCount === 4 ? goldAccent : '#fff', letterSpacing: '-5px', lineHeight: 0.9, transition: 'color 0.5s ease', textShadow: caughtCount === 4 ? `0 0 40px ${goldAccent}50` : 'none' }}>
                    {currentSpeed.toFixed(1)}
                  </div>
                  <p style={{ fontSize: '11px', letterSpacing: '6px', color: 'rgba(255,255,255,0.2)', marginTop: '8px' }}>KM/H</p>
                  <div style={{ marginTop: '25px', padding: '8px 18px', borderRadius: '20px', background: 'rgba(255,255,255,0.02)', border: `1px solid ${caughtCount > 0 ? goldAccent + '30' : 'rgba(255,255,255,0.08)'}` }}>
                    <span style={{ fontSize: '11px', letterSpacing: '2px', color: caughtCount > 0 ? goldAccent : 'rgba(255,255,255,0.4)' }}>
                      {caughtCount === 0 && 'PERSIGUIENDO'}
                      {caughtCount === 1 && '● AMATEUR'}
                      {caughtCount === 2 && '●● TU MEJOR'}
                      {caughtCount === 3 && '●●● PRO'}
                      {caughtCount === 4 && '●●●● ÉLITE'}
                    </span>
                  </div>
                </div>

                <div style={{ padding: '25px 25px 40px 0', display: 'flex', justifyContent: 'center', alignItems: 'center', gap: '25px' }}>
                  <div style={{ fontFamily: "'DM Mono'", fontSize: '42px', fontWeight: '400', color: timeLeft <= 5 ? goldAccent : 'rgba(255,255,255,0.4)', animation: timeLeft <= 5 ? 'pulse 1s infinite' : 'none' }}>{timeLeft}</div>
                  <button onClick={() => setIsPaused(!isPaused)} style={{ width: '48px', height: '48px', borderRadius: '50%', background: isPaused ? `linear-gradient(135deg, ${goldAccent}, #B8962E)` : 'transparent', border: `1px solid ${isPaused ? 'transparent' : 'rgba(255,255,255,0.15)'}`, color: isPaused ? '#0a0a0a' : 'rgba(255,255,255,0.5)', fontSize: '14px', cursor: 'pointer' }}>
                    {isPaused ? '▶' : '❚❚'}
                  </button>
                </div>
              </>
            )}

            {phase === 'rest' && (
              <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', padding: '40px' }}>
                <p style={{ fontSize: '10px', letterSpacing: '5px', color: 'rgba(255,255,255,0.25)', marginBottom: '25px' }}>RECUPERANDO</p>
                <div style={{ fontFamily: "'DM Mono'", fontSize: '85px', color: 'rgba(255,255,255,0.3)' }}>{timeLeft}</div>
                <div style={{ marginTop: '45px', display: 'flex', gap: '10px' }}>
                  {rivals.map(r => (
                    <div key={r.id} style={{ width: '48px', height: '48px', borderRadius: '10px', background: r.caught ? `${goldAccent}20` : 'rgba(255,255,255,0.02)', border: `1px solid ${r.caught ? goldAccent : 'rgba(255,255,255,0.08)'}`, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                      {r.caught ? <span style={{ color: goldAccent, fontSize: '16px' }}>✓</span> : <span style={{ fontSize: '8px', color: 'rgba(255,255,255,0.3)' }}>{r.name.substring(0, 3)}</span>}
                    </div>
                  ))}
                </div>
                <p style={{ marginTop: '20px', fontSize: '12px', color: caughtCount > 0 ? goldAccent : 'rgba(255,255,255,0.4)', letterSpacing: '2px' }}>{caughtCount}/4 ALCANZADOS</p>
              </div>
            )}

            {phase === 'complete' && (
              <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', padding: '40px' }}>
                <div style={{ display: 'flex', gap: '10px', marginBottom: '30px' }}>
                  {rivals.map(r => (
                    <div key={r.id} style={{ width: '44px', height: '44px', borderRadius: '10px', background: r.caught ? `linear-gradient(135deg, ${goldAccent}, ${goldLight})` : 'rgba(255,255,255,0.03)', border: r.caught ? 'none' : '1px solid rgba(255,255,255,0.1)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                      {r.caught && <span style={{ color: '#0a0a0a' }}>✓</span>}
                    </div>
                  ))}
                </div>
                <p style={{ fontSize: '20px', letterSpacing: '6px', color: caughtCount >= 3 ? goldAccent : 'rgba(255,255,255,0.6)', fontWeight: '300' }}>
                  {caughtCount === 4 ? 'PERFECTO' : caughtCount >= 2 ? 'BIEN' : 'SIGUE INTENTANDO'}
                </p>
                <p style={{ fontSize: '12px', color: 'rgba(255,255,255,0.4)', marginTop: '8px' }}>{caughtCount}/4 objetivos alcanzados</p>
                <button onClick={reset} style={{ marginTop: '45px', padding: '14px 35px', background: 'transparent', border: `1px solid ${goldAccent}50`, borderRadius: '30px', color: goldAccent, fontSize: '12px', letterSpacing: '4px', cursor: 'pointer' }}>OTRA VEZ</button>
              </div>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}
