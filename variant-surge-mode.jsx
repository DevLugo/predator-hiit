import React, { useState, useEffect } from 'react';

// VARIANTE 2: SURGE MODE
// Concepto: Cada rival es un nivel de energía. Alcánzalos uno por uno.
// Psicología: Progresión clara, logros escalonados, momentum positivo
// Diseño: Minimalista elegante + Barra lateral con los 4 niveles
// Colores: Verde esmeralda, blanco, negro - fresco, energético, premium

export default function SurgeMode() {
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
      
      // Update rivals
      setRivals(prev => {
        const updated = prev.map(r => ({
          ...r,
          distance: r.distance + r.speedMs * dt,
          caught: r.caught || newUserDist >= r.distance
        }));
        
        const newCaught = updated.filter(r => r.caught).length;
        setCaughtCount(newCaught);
        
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

  const accentColor = '#10B981'; // Emerald green
  const accentLight = '#34D399';

  return (
    <div style={{
      minHeight: '100vh',
      background: '#09090B',
      fontFamily: "'Inter', system-ui, sans-serif",
      display: 'flex',
      justifyContent: 'center',
      alignItems: 'center',
      padding: '20px'
    }}>
      <style>{`
        @import url('https://fonts.googleapis.com/css2?family=Inter:wght@200;300;400;500;600&family=JetBrains+Mono:wght@400;500;600&display=swap');
        
        @keyframes fadeIn {
          from { opacity: 0; }
          to { opacity: 1; }
        }
        @keyframes pulse {
          0%, 100% { opacity: 1; }
          50% { opacity: 0.5; }
        }
        @keyframes catchPulse {
          0% { transform: scale(1); opacity: 1; }
          50% { transform: scale(1.2); opacity: 0.8; }
          100% { transform: scale(1); opacity: 1; }
        }
        @keyframes levelUp {
          0% { background-position: 0% 50%; }
          100% { background-position: 100% 50%; }
        }
        @keyframes dotPulse {
          0%, 100% { transform: scale(1); }
          50% { transform: scale(1.3); }
        }
      `}</style>
      
      <div style={{
        width: '375px',
        height: '812px',
        background: '#09090B',
        borderRadius: '44px',
        overflow: 'hidden',
        position: 'relative',
        boxShadow: caughtCount >= 3 
          ? `0 0 60px ${accentColor}20`
          : '0 30px 60px rgba(0,0,0,0.6)',
        border: '1px solid rgba(255,255,255,0.06)',
        transition: 'all 0.5s ease'
      }}>
        
        {/* Status Bar */}
        <div style={{
          height: '50px',
          display: 'flex',
          justifyContent: 'space-between',
          alignItems: 'center',
          padding: '0 28px',
          color: 'rgba(255,255,255,0.35)',
          fontSize: '13px'
        }}>
          <span>9:41</span>
          <span style={{ 
            letterSpacing: '4px', 
            fontSize: '10px',
            color: accentColor,
            fontWeight: '500'
          }}>
            SURGE
          </span>
          <span style={{ fontSize: '12px' }}>●●●○</span>
        </div>

        <div style={{
          height: 'calc(100% - 50px)',
          display: 'flex',
          position: 'relative'
        }}>
          
          {/* LEVELS BAR - Left side */}
          {phase === 'sprint' && (
            <div style={{
              position: 'absolute',
              left: '20px',
              top: '20px',
              bottom: '100px',
              width: '44px',
              display: 'flex',
              flexDirection: 'column',
              justifyContent: 'space-between'
            }}>
              {[...rivals].reverse().map((rival, index) => {
                const isNext = nextTarget?.id === rival.id;
                const gap = rival.distance - userDistance;
                
                return (
                  <div key={rival.id} style={{
                    display: 'flex',
                    flexDirection: 'column',
                    alignItems: 'center',
                    gap: '6px'
                  }}>
                    {/* Level indicator */}
                    <div style={{
                      width: '36px',
                      height: '36px',
                      borderRadius: '10px',
                      background: rival.caught 
                        ? `linear-gradient(135deg, ${accentColor}, ${accentLight})`
                        : isNext 
                        ? 'rgba(255,255,255,0.1)'
                        : 'rgba(255,255,255,0.03)',
                      border: rival.caught 
                        ? 'none'
                        : `1px solid ${isNext ? accentColor + '50' : 'rgba(255,255,255,0.08)'}`,
                      display: 'flex',
                      alignItems: 'center',
                      justifyContent: 'center',
                      transition: 'all 0.3s ease',
                      animation: rival.caught ? 'catchPulse 0.5s ease' : 'none'
                    }}>
                      {rival.caught ? (
                        <span style={{ color: '#09090B', fontSize: '16px' }}>✓</span>
                      ) : (
                        <span style={{
                          fontFamily: "'JetBrains Mono'",
                          fontSize: '10px',
                          color: isNext ? accentColor : 'rgba(255,255,255,0.4)',
                          fontWeight: '500'
                        }}>
                          {gap > 0 ? gap.toFixed(0) : '0'}m
                        </span>
                      )}
                    </div>
                    
                    {/* Label */}
                    <span style={{
                      fontSize: '7px',
                      letterSpacing: '1px',
                      color: rival.caught ? accentColor : 'rgba(255,255,255,0.3)',
                      fontWeight: '500',
                      textAlign: 'center',
                      lineHeight: 1.2
                    }}>
                      {rival.name.split(' ')[0]}
                    </span>
                    
                    {/* Connector line */}
                    {index < 3 && (
                      <div style={{
                        width: '1px',
                        height: '30px',
                        background: `linear-gradient(to bottom, 
                          ${rivals[3-index].caught ? accentColor : 'rgba(255,255,255,0.1)'}, 
                          ${rivals[2-index]?.caught ? accentColor : 'rgba(255,255,255,0.1)'}
                        )`,
                        marginTop: '4px'
                      }}/>
                    )}
                  </div>
                );
              })}
            </div>
          )}

          {/* Main content */}
          <div style={{
            flex: 1,
            display: 'flex',
            flexDirection: 'column',
            paddingLeft: phase === 'sprint' ? '70px' : '0'
          }}>
          
            {/* ============ READY ============ */}
            {phase === 'ready' && (
              <div style={{
                flex: 1,
                display: 'flex',
                flexDirection: 'column',
                alignItems: 'center',
                justifyContent: 'center',
                padding: '40px',
                animation: 'fadeIn 0.8s ease'
              }}>
                {/* Levels preview */}
                <div style={{
                  display: 'flex',
                  gap: '12px',
                  marginBottom: '50px'
                }}>
                  {rivals.map((r, i) => (
                    <div key={r.id} style={{
                      width: '40px',
                      height: '40px',
                      borderRadius: '10px',
                      border: `1px solid ${accentColor}${30 + i * 20}`,
                      display: 'flex',
                      alignItems: 'center',
                      justifyContent: 'center'
                    }}>
                      <span style={{
                        fontSize: '8px',
                        color: `${accentColor}`,
                        opacity: 0.4 + i * 0.2,
                        letterSpacing: '1px'
                      }}>
                        {r.name.split(' ')[0].substring(0, 3)}
                      </span>
                    </div>
                  ))}
                </div>
                
                <p style={{
                  fontSize: '11px',
                  letterSpacing: '6px',
                  color: 'rgba(255,255,255,0.3)',
                  marginBottom: '25px'
                }}>
                  4 NIVELES
                </p>
                
                <div style={{
                  fontFamily: "'JetBrains Mono', monospace",
                  fontSize: '150px',
                  fontWeight: '400',
                  color: 'rgba(255,255,255,0.9)',
                  lineHeight: 0.85
                }}>
                  {timeLeft}
                </div>
                
                <p style={{
                  fontSize: '12px',
                  letterSpacing: '6px',
                  color: accentColor,
                  marginTop: '40px',
                  fontWeight: '400',
                  opacity: 0.7
                }}>
                  ALCÁNZALOS
                </p>
              </div>
            )}

            {/* ============ SPRINT ============ */}
            {phase === 'sprint' && (
              <>
                {/* Top info */}
                <div style={{
                  display: 'flex',
                  justifyContent: 'space-between',
                  alignItems: 'center',
                  padding: '15px 25px 15px 0'
                }}>
                  <span style={{
                    fontFamily: "'JetBrains Mono'",
                    fontSize: '12px',
                    color: 'rgba(255,255,255,0.35)'
                  }}>
                    {currentSprint}/{totalSprints}
                  </span>
                  
                  {/* Caught counter */}
                  <div style={{
                    display: 'flex',
                    gap: '6px'
                  }}>
                    {rivals.map(r => (
                      <div key={r.id} style={{
                        width: '8px',
                        height: '8px',
                        borderRadius: '50%',
                        background: r.caught ? accentColor : 'rgba(255,255,255,0.15)',
                        transition: 'background 0.3s ease'
                      }}/>
                    ))}
                  </div>
                  
                  <span style={{
                    fontFamily: "'JetBrains Mono'",
                    fontSize: '12px',
                    color: 'rgba(255,255,255,0.35)'
                  }}>
                    {elapsedTime}s
                  </span>
                </div>

                {/* Next target card */}
                {nextTarget && (
                  <div style={{
                    margin: '10px 25px 10px 0',
                    padding: '22px',
                    background: 'rgba(255,255,255,0.02)',
                    borderRadius: '16px',
                    border: `1px solid ${accentColor}20`,
                    transition: 'all 0.3s ease'
                  }}>
                    <div style={{
                      display: 'flex',
                      justifyContent: 'space-between',
                      alignItems: 'center'
                    }}>
                      <div>
                        <p style={{
                          fontSize: '9px',
                          letterSpacing: '3px',
                          color: accentColor,
                          margin: 0,
                          fontWeight: '500',
                          opacity: 0.8
                        }}>
                          SIGUIENTE
                        </p>
                        <p style={{
                          fontSize: '16px',
                          color: 'rgba(255,255,255,0.8)',
                          margin: '6px 0 0',
                          fontWeight: '500',
                          letterSpacing: '2px'
                        }}>
                          {nextTarget.name}
                        </p>
                        <p style={{
                          fontFamily: "'JetBrains Mono'",
                          fontSize: '11px',
                          color: 'rgba(255,255,255,0.4)',
                          margin: '4px 0 0'
                        }}>
                          {nextTarget.speedKmh} km/h
                        </p>
                      </div>
                      
                      <div style={{ textAlign: 'right' }}>
                        <div style={{
                          fontFamily: "'JetBrains Mono'",
                          fontSize: '34px',
                          fontWeight: '500',
                          color: '#fff',
                          letterSpacing: '-1px'
                        }}>
                          {Math.max(0, nextTarget.distance - userDistance).toFixed(1)}m
                        </div>
                        <p style={{
                          fontSize: '9px',
                          letterSpacing: '2px',
                          color: 'rgba(255,255,255,0.4)',
                          margin: '4px 0 0'
                        }}>
                          DISTANCIA
                        </p>
                      </div>
                    </div>

                    {/* Progress to target */}
                    <div style={{
                      marginTop: '18px',
                      height: '3px',
                      background: 'rgba(255,255,255,0.08)',
                      borderRadius: '2px',
                      overflow: 'hidden'
                    }}>
                      <div style={{
                        height: '100%',
                        width: `${Math.max(0, 100 - ((nextTarget.distance - userDistance) / 15) * 100)}%`,
                        background: `linear-gradient(90deg, ${accentColor}, ${accentLight})`,
                        borderRadius: '2px',
                        transition: 'width 0.3s ease'
                      }}/>
                    </div>
                  </div>
                )}

                {/* All caught */}
                {!nextTarget && caughtCount === 4 && (
                  <div style={{
                    margin: '10px 25px 10px 0',
                    padding: '25px',
                    background: `linear-gradient(135deg, ${accentColor}15, ${accentColor}05)`,
                    borderRadius: '16px',
                    border: `1px solid ${accentColor}40`,
                    textAlign: 'center'
                  }}>
                    <span style={{
                      fontSize: '16px',
                      color: accentColor,
                      letterSpacing: '4px',
                      fontWeight: '500'
                    }}>
                      ✓ TODOS ALCANZADOS
                    </span>
                  </div>
                )}

                {/* SPEED */}
                <div style={{
                  flex: 1,
                  display: 'flex',
                  flexDirection: 'column',
                  alignItems: 'center',
                  justifyContent: 'center',
                  paddingRight: '25px'
                }}>
                  <p style={{
                    fontSize: '9px',
                    letterSpacing: '5px',
                    color: 'rgba(255,255,255,0.25)',
                    marginBottom: '12px'
                  }}>
                    VELOCIDAD
                  </p>
                  
                  <div style={{
                    fontFamily: "'JetBrains Mono', monospace",
                    fontSize: '90px',
                    fontWeight: '500',
                    color: caughtCount === 4 ? accentColor : '#fff',
                    letterSpacing: '-5px',
                    lineHeight: 0.9,
                    transition: 'color 0.5s ease',
                    textShadow: caughtCount === 4 ? `0 0 40px ${accentColor}50` : 'none'
                  }}>
                    {currentSpeed.toFixed(1)}
                  </div>
                  
                  <p style={{
                    fontSize: '11px',
                    letterSpacing: '6px',
                    color: 'rgba(255,255,255,0.2)',
                    marginTop: '8px'
                  }}>
                    KM/H
                  </p>

                  {/* Level indicator */}
                  <div style={{
                    marginTop: '25px',
                    padding: '8px 18px',
                    borderRadius: '20px',
                    background: 'rgba(255,255,255,0.03)',
                    border: '1px solid rgba(255,255,255,0.08)'
                  }}>
                    <span style={{
                      fontSize: '11px',
                      letterSpacing: '2px',
                      color: caughtCount > 0 ? accentColor : 'rgba(255,255,255,0.4)'
                    }}>
                      {caughtCount === 0 && 'PERSIGUIENDO'}
                      {caughtCount === 1 && '● AMATEUR'}
                      {caughtCount === 2 && '●● TU MEJOR'}
                      {caughtCount === 3 && '●●● PRO'}
                      {caughtCount === 4 && '●●●● ÉLITE'}
                    </span>
                  </div>
                </div>

                {/* Timer */}
                <div style={{
                  padding: '25px 25px 40px 0',
                  display: 'flex',
                  justifyContent: 'center',
                  alignItems: 'center',
                  gap: '25px'
                }}>
                  <div style={{
                    fontFamily: "'JetBrains Mono'",
                    fontSize: '42px',
                    fontWeight: '400',
                    color: timeLeft <= 5 ? accentColor : 'rgba(255,255,255,0.4)',
                    animation: timeLeft <= 5 ? 'pulse 1s infinite' : 'none'
                  }}>
                    {timeLeft}
                  </div>
                  
                  <button
                    onClick={() => setIsPaused(!isPaused)}
                    style={{
                      width: '48px',
                      height: '48px',
                      borderRadius: '50%',
                      background: isPaused 
                        ? `linear-gradient(135deg, ${accentColor}, ${accentLight})`
                        : 'transparent',
                      border: `1px solid ${isPaused ? 'transparent' : 'rgba(255,255,255,0.15)'}`,
                      color: isPaused ? '#09090B' : 'rgba(255,255,255,0.5)',
                      fontSize: '14px',
                      cursor: 'pointer'
                    }}
                  >
                    {isPaused ? '▶' : '❚❚'}
                  </button>
                </div>
              </>
            )}

            {/* ============ REST ============ */}
            {phase === 'rest' && (
              <div style={{
                flex: 1,
                display: 'flex',
                flexDirection: 'column',
                alignItems: 'center',
                justifyContent: 'center',
                padding: '40px'
              }}>
                <p style={{
                  fontSize: '10px',
                  letterSpacing: '5px',
                  color: 'rgba(255,255,255,0.25)',
                  marginBottom: '25px'
                }}>
                  RECUPERANDO
                </p>
                
                <div style={{
                  fontFamily: "'JetBrains Mono'",
                  fontSize: '85px',
                  color: 'rgba(255,255,255,0.3)'
                }}>
                  {timeLeft}
                </div>

                {/* Results */}
                <div style={{
                  marginTop: '45px',
                  display: 'flex',
                  gap: '12px'
                }}>
                  {rivals.map(r => (
                    <div key={r.id} style={{
                      width: '50px',
                      height: '50px',
                      borderRadius: '12px',
                      background: r.caught ? `${accentColor}20` : 'rgba(255,255,255,0.02)',
                      border: `1px solid ${r.caught ? accentColor : 'rgba(255,255,255,0.08)'}`,
                      display: 'flex',
                      alignItems: 'center',
                      justifyContent: 'center'
                    }}>
                      <span style={{
                        fontSize: r.caught ? '18px' : '8px',
                        color: r.caught ? accentColor : 'rgba(255,255,255,0.3)'
                      }}>
                        {r.caught ? '✓' : r.name.split(' ')[0].substring(0, 3)}
                      </span>
                    </div>
                  ))}
                </div>
                
                <p style={{
                  marginTop: '20px',
                  fontSize: '12px',
                  color: caughtCount > 0 ? accentColor : 'rgba(255,255,255,0.4)',
                  letterSpacing: '2px'
                }}>
                  {caughtCount}/4 ALCANZADOS
                </p>
              </div>
            )}

            {/* ============ COMPLETE ============ */}
            {phase === 'complete' && (
              <div style={{
                flex: 1,
                display: 'flex',
                flexDirection: 'column',
                alignItems: 'center',
                justifyContent: 'center',
                padding: '40px'
              }}>
                <div style={{
                  display: 'flex',
                  gap: '10px',
                  marginBottom: '30px'
                }}>
                  {rivals.map(r => (
                    <div key={r.id} style={{
                      width: '44px',
                      height: '44px',
                      borderRadius: '10px',
                      background: r.caught 
                        ? `linear-gradient(135deg, ${accentColor}, ${accentLight})`
                        : 'rgba(255,255,255,0.03)',
                      border: r.caught ? 'none' : '1px solid rgba(255,255,255,0.1)',
                      display: 'flex',
                      alignItems: 'center',
                      justifyContent: 'center'
                    }}>
                      {r.caught && <span style={{ color: '#09090B' }}>✓</span>}
                    </div>
                  ))}
                </div>
                
                <p style={{
                  fontSize: '18px',
                  letterSpacing: '6px',
                  color: caughtCount >= 3 ? accentColor : 'rgba(255,255,255,0.6)'
                }}>
                  {caughtCount === 4 ? 'PERFECTO' : 
                   caughtCount >= 2 ? 'BIEN' : 
                   'SIGUE INTENTANDO'}
                </p>
                
                <p style={{
                  fontSize: '12px',
                  color: 'rgba(255,255,255,0.4)',
                  marginTop: '8px'
                }}>
                  {caughtCount}/4 niveles alcanzados
                </p>

                <button
                  onClick={reset}
                  style={{
                    marginTop: '45px',
                    padding: '14px 35px',
                    background: 'transparent',
                    border: `1px solid ${accentColor}50`,
                    borderRadius: '30px',
                    color: accentColor,
                    fontSize: '12px',
                    letterSpacing: '4px',
                    cursor: 'pointer'
                  }}
                >
                  OTRA VEZ
                </button>
              </div>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}
