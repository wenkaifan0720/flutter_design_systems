((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={aXu:function aXu(d,e,f,g){var _=this
_.c=d
_.e=e
_.f=f
_.a=g},eyh:function eyh(){},eye:function eye(d){this.a=d},eyc:function eyc(d,e){this.a=d
this.b=e},eyf:function eyf(d,e){this.a=d
this.b=e},eyd:function eyd(d,e,f){this.a=d
this.b=e
this.c=f},eyg:function eyg(d){this.a=d},
nNe(d){var x,w,v,u,t,s=null,r=Q.we(d.a.c).a,q=r[3],p=r[1],o=r[0],n=r[2]
r=d.a.c.b.b
x=new D.e(r).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(r).aW(q)
w=new D.e(d.a.c.b.b).mF(q)
v=p===0
u=v?s:new D.e(d.a.c.b.b).aW(Math.abs(p))
A:{if(0===p){t=s
break A}if(p>0){t=K.dS
break A}t=K.eR
break A}r=A.n65(u,v?s:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),s,x,t,r,w)
x=d.a.c.b.b
w=new D.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new D.e(x).aW(o)
u=new D.e(d.a.c.b.b).mF(o)
return B.a([r,A.n65(s,s,new D.e(d.a.c.b.b).pX(n),w,s,x,u)],y.X)},
ovC(d){var x,w,v,u=null,t=d.a.c.glk().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pg(x.gpy(),t)
x=A.n65(u,u,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x,u)
break A}return x},
nMm(d,e,f){var x=null
return E.FH(B.h(B.a([new E.a1Z(new B.aI(new A.keG(e),x),x,G.eu9,x),f],y.p),C.k,x,C.b,C.j,8,C.c),!1,x,x,x,x)},
nMT(d){var x="When you worked",w="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",v="Wann du gearbeitet hast",u=Q.wc(d.a.c),t=d.a.c,s=t.b.b
return A.nMm(d,new D.e(s).j(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),new E.btP(u.c,u.a,u.b,new D.e(s).j(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),0,60,new D.e(s).gl9(),Q.wd(t),null))},
nMA(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new D.e(d.a.c.b.b).j(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glk().length,n=d.a,m=d.c
if(o===0){q=new D.e(n.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
m.toString
m=E.c5(m)
p.push(B.d(q,w,w,w,w,w,w,w,w,w,(m==null?$.c2():m).b.e,w,w,w,w,w))}else{o=new D.e(n.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
m.toString
m=E.c5(m)
o=B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.c2():m).b.e,w,w,w,w,w)
n=d.a.c
m=new D.e(n.b.b).j(v,u,t,s)
n=Q.wa(n)
x=d.a.c
C.d.D(p,B.a([o,new E.bu1(n,m,new A.keY(d),new D.e(x.b.b).gl9(),Q.wb(x),e,w)],q))}return A.nMm(d,r,B.h(p,C.k,w,C.b,C.j,12,C.c))},
otH(d){var x=null
return AP.vG(B.J(x,x,x,B.tS(C.m,x,d.e,C.dZ,B.uK(),new A.jeD(d),x,x,C.j2,!1,x,C.jf),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.jeE(d),y.H)},
otC(d,e){return new I.a5(new A.jef(d),null)},
otA(a2){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null,i="Clear",h="\u0645\u0633\u062d",g="\u30af\u30ea\u30a2",f="Leeren",e=a2.a.c,d=e.c,a0=e.gjo(),a1=J.hg(a2.a.c.z.a[3])&&d.gne()
e=a2.a.c
x=e.gdU()
e=e.b.b
w=B.d(new D.e(e).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j)
v=y.p
w=E.aXq(B.a([a2.Te(AK.qb,new D.e(e).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren"),x),a2.gxa()],v),j,w)
e=a2.a.c.b.b
u=new D.e(e).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID")
t=new D.e(e).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
t=E.npO(new D.e(e).j(i,h,g,f),a2.f,u,new A.je_(a2),t)
u=A.otG(a2)
e=d.gj_()
s=a2.a
if(e===0)e=new D.e(s.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{e=s.c.b.b
e=new D.e(e).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(e).dI(d.gj_())+")"}u=E.jw(B.d(e,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),G.dCi,!1,j,u)
e=a2.a.c
s=e.e
e=e.b.b
e=B.a([t,F.bc(M.K,B.a([u,E.jw(B.d(s?new D.e(e).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(e).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),j,!1,j,new A.je0(a2))],v),M.av,C.y,M.K,4,8,j)],v)
if(d.gj_()>0){u=B.a([],v)
t=d.a
if(t!==L.fl)u.push(E.npD(B.d(new D.e(a2.a.c.b.b).tk(t),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),new D.e(a2.a.c.b.b).j(i,h,g,f),new A.je1(a2),j,!0))
for(t=d.d,t=t.gaO(t);t.B();){s=t.gF()
u.push(new E.abf(new B.N(a2.a.c.c4(s),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),!0,j,new A.je2(a2,s),new D.e(a2.a.c.b.b).j(i,h,g,f),j))}for(t=d.e,t=t.gaO(t);t.B();){s=t.gF()
u.push(new E.abf(new B.N(a2.a.c.cW(s),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),!0,j,new A.je3(a2,s),new D.e(a2.a.c.b.b).j(i,h,g,f),j))}e.push(A6.i3(u,M.av,8,8))}u=a2.a.c
if(u.e){t=y.N
u=B.J(j,j,j,E.n68(B.d(new D.e(u.b.b).om(T.fI(u.d,t).a.a),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),Z.a27),!1,j,j,j,j,j,!1,j,!1,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,!0,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,C.o,j)
s=new D.e(a2.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
r=B.a([],v)
for(q=A.nKX(a2,T.fI(a2.a.c.d,t)),p=y.v,o=0;o<3;++o){n=q[o]
m=n.b
l=a2.a.c
k=B.my(t)
k.D(0,l.d)
l=new T.lE(k,p).gaf(0)===0?j:n.c
r.push(new E.buc(m,new E.abg(new B.c4(n.a,17,j,j,j,j,j,j,j,j,j,j,j,j),m,l,j,j,j),j))}t=E.n6a(r,s)
s=a2.a.c
e.push(F.bc(M.K,B.a([u,t,E.jw(B.d(new D.e(s.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),j,!1,j,s.gol())],v),M.ax,C.y,M.K,8,8,j))}e.push(a2.jR(new A.je4(a0,a1,a2)))
return E.npN(A.aXE(B.h(e,C.k,j,C.b,C.j,12,C.c),j,!0,w),x)},
otD(d,e){var x,w,v,u=null,t=e.a,s=y.N,r=B.cs([t],s),q=A.nKY(d,r),p=d.a.c,o=p.b.b,n=new D.e(o).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen"),m=e.b
o=B.d(D.aW(m,o),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
p=p.c4(e.d)
x=d.a.c.b.b
w=x===H.ao?"\u060c ":" \xb7 "
x=B.d(p+w+new D.e(x).hH(e.f),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
p=d.a.c
if(p.e)p=T.fI(p.d,s).a.k(0,t)
else{p=p.as
p=(p==null?u:p.b.a)===t}w=d.a.c
if(w.e){t=T.fI(w.d,s).a.k(0,t)
t=E.crY(new A.jeh(d,e),D.aW(m,d.a.c.b.b),!1,t)}else t=new E.WG(w.cW(e.e),30,u,u)
v=new E.btF(q,E.HN(!1,u,t,new A.jei(d,e),p,!1,u,x,o,u),n,u)
if(d.a.c.e)return v
return F.C(B.a([F.R(v,1),new B.n(AJ.mh,A.otB(d,r),u)],y.p),C.h,u,C.b,C.j,0,u,u)},
otB(d,e){return E.npJ(new A.je5(d,e),A.nKY(d,e),new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen"))},
nKY(d,e){var x,w,v,u,t,s,r=null,q=y.aJ,p=B.a([],q)
for(x=I.a_(A.nKX(d,e),0,y.aL),w=J.O(x.a),x=x.b,v=new I.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Z())
t=u.b
s=B.a([],q)
if(u.a===2)s.push(AI.HK)
s.push(new AH.cV(t.b,r,r,t.c,r,r,r,r,!1,!1))
C.d.D(p,s)}return p},
nKX(d,e){var x,w,v,u=e.gf6(e)&&J.n8(d.a.c.z.a[3],new A.jdR(e)).cJ(0,new A.jdS()),t=d.a
if(u){x=t.c
w=new D.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=t.c
w=new D.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}t.toString
w=w.b.b
return B.a([new B.Mq(Ad.jt,x,new A.jdT(d,e,u)),new B.Mq(AF.FW,new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),new A.jdU(d,e)),new B.Mq(AG.nj,new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),new A.jdV(d,e))],y.a8)},
c3y(d,e,f){var x=0,w=B.ar(y.H),v,u,t
var $async$c3y=B.as(function(g,h){if(g===1)return B.ao(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cH(),$async$c3y)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$c3y,w)},
dET(d,e){var x=0,w=B.ar(y.H),v,u,t,s
var $async$dET=B.as(function(f,g){if(f===1)return B.ao(g,w)
for(;;)switch(x){case 0:s=d.c
s.toString
v=d.a.c.b.b
u=new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben")
x=2
return B.ae(A.m9Y(null,new A.je7(d),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),s,u,y.N),$async$dET)
case 2:t=g
x=t!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.c3y(d,e,new A.je8(d,e,t)),$async$dET)
case 5:case 4:return B.ap(null,w)}})
return B.aq($async$dET,w)},
nKZ(d){var x
d.f.fJ(M.ds)
x=d.a.c
new A.jeg().$1(x.c)
x.W()},
otF(d){return new A.jez(d)},
jej(d){return A.otE(d)},
otE(d){var x=0,w=B.ar(y.H),v,u,t,s,r
var $async$jej=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:t={}
s=d.a.c
r=s.c
t.a=r.a
t.b=r.b
t.c=r.d
t.d=r.e
v=d.c
v.toString
s=s.b.b
u=new D.e(s).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
x=2
return B.ae(A.m9Y(new A.jex(t,d),new A.jey(t,d),new D.e(s).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,u,y.H),$async$jej)
case 2:return B.ap(null,w)}})
return B.aq($async$jej,w)},
otG(d){return new A.jeA(d)},
oER(d){return new I.a5(new A.m2S(d),null)},
m9Y(d,e,f,g,h,i){var x,w,v,u=null
if(B.a2(g,C.ab,y.w).w.a.a<600){x=B.aB(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.maV(x,i))
return E.o3c(e,g,v==null?C.aC:v,w,i)}return E.mZm(new A.maW(d,h,e,f,i),g,i)},
oAr(d){var x=null,w=d.a.c,v=w.w
w=B.d(new D.e(w.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
w=E.aXq(B.a([d.gxa()],y.p),x,w)
return A.aXE(d.jR(new A.lA5(d,v)),x,!0,w)},
nPp(d){var x,w=null,v=new A.lzH(d),u=v.$3(AQ.r9,new D.e(d.a.c.b.b).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche"),-1),t=d.a.c
t=new D.e(t.b.b).oY(t.Q,!0)
x=d.c
x.toString
x=E.c5(x)
return F.C(B.a([u,F.R(B.d(t,w,w,w,w,w,w,w,w,w,(x==null?$.c2():x).b.f,C.a1,w,w,w,w),1),v.$3(AR.r8,new D.e(d.a.c.b.b).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche"),1)],y.p),C.h,w,C.b,C.j,8,w,w)},
oAp(a2){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="Hours logged",g="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",f="Erfasste Stunden",e=a2.a.c,d=e.Q,a0=e.ml(d),a1=J.kz(7,y.k)
for(x=0;x<7;++x)a1[x]=B.U(B.an(d),B.av(d),B.aF(d)+x,0,0,0,0)
w=a2.a.c.jb(d)
e=a2.a.c
v=e.b.e
u=AS.vc(e)
e=a2.c
e.toString
e=B.S(e,C.z)
e=e==null?i:e.gR()
t=(e==null?C.w:e).Z(1)
e=a2.c
e.toString
e=E.c5(e)
s=(e==null?$.c2():e).b
e=a2.a.c.b.b
r=new D.e(e).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
q=new D.e(e).gn4()
p=E.npI(i,r,i,u.b,i,new D.e(e).ps(w,v),160*C.i.G(t,1,1.6),u.a,q)
q=a2.a.c.b.b
e=y.p
o=B.h(B.a([B.d(new D.e(q).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),i,i,i,i,i,i,i,i,i,s.r,i,i,i,i,i),B.d(new D.e(q).aW(v),i,i,i,i,i,i,i,i,i,s.c,i,i,i,i,i),B.d(new D.e(a2.a.c.b.b).oU(w,v),i,i,i,i,i,i,i,i,i,s.e,i,i,i,i,i)],e),C.v,i,C.b,C.j,4,C.c)
q=B.a([],e)
if(t>1.4)C.d.D(q,B.a([B.Q(p,i,i),o],e))
else q.push(F.C(B.a([p,F.R(o,1)],e),C.h,i,C.b,C.j,18,i,i))
e=B.a([],y.s)
for(n=0;n<7;++n){m=a1[n]
r=a2.a.c.b.b
e.push(r===H.ao?H.cd[B.b5(m)-1]:new D.e(r).gcr()[B.b5(m)-1])}r=new D.e(a2.a.c.b.b).j(h,g,"\u8a18\u9332\u3057\u305f\u6642\u9593",f)
l=B.a([],y.n)
if(a0.length!==0)for(k=a2.a.c.hq(d),n=0;n<7;++n)l.push(k[n]/60)
r=B.a([new E.MU(r,l)],y.Q)
l=a2.a.c.b.b
k=new D.e(l).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst")
l=new D.e(l).j(h,g,"\u8a18\u9332\u3057\u305f\u6642\u9593",f)
j=a2.c
j.toString
j=B.S(j,C.z)
j=j==null?i:j.gR()
q.push(E.npB(k,154+24*C.i.G((j==null?C.w:j).Z(1)-1,0,1),e,l,r,new A.lzG(a2)))
e=A.nPq(a2)
q.push(E.HM(!1,B.d(new D.e(a2.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),A4.aCo,i,e))
return E.FH(B.h(q,C.k,i,C.b,C.j,16,C.c),!1,i,i,i,i)},
oAo(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0=a3.a.c,a1=a0.Q,a2=a0.ml(a1)
a0=a3.c
a0.toString
a0=B.S(a0,C.z)
a0=a0==null?d:a0.gR()
x=(a0==null?C.w:a0).Z(1)>=1.6
if(a2.length===0)return E.btL(d,d,B.d(new D.e(a3.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d))
a0=a3.a.c.pt(a1,a4)
w=y.p
v=B.a([],w)
for(u=a3.a.c.nj(a1),t=u.length,s=0;s<u.length;u.length===t||(0,B.H)(u),++s){r=u[s]
q=new D.e(a3.a.c.b.b).ni(r)
p=a3.a.c
p=new D.e(p.b.b).aW(p.hq(a1)[B.b5(r)-1])
o=B.a([],w)
for(n=C.d.gaO(a2),m=new B.mb(n,new A.lzE(r));m.B();){l=n.gF()
k=a3.a.c.b.b
j=l.a
i=D.aW(j[3],k)
k=new D.e(k).fN(j[5])
h=new D.e(a3.a.c.b.b).fN(j[1])
g=a3.a.c
f=g.b.b===H.ao?"\u060c ":" \xb7 "
g=g.c4(j[4])
e=x?"\n"+new D.e(a3.a.c.b.b).aW(j[1]-j[5]):""
j=x?d:new B.N(new D.e(a3.a.c.b.b).aW(j[1]-j[5]),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
o.push(new E.abi(new B.N(i,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.N(k+"\u2013"+h+f+g+e,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),d,j,d,!1,d,!1,d,d))}v.push(new E.a1Y(new B.N(q,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.N(p,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),B.h(o,C.k,d,C.b,C.j,0,C.c),d,d,r,d))}return E.npz(v,a0,B5.dF,!0,new A.lzF(a3,a1),y.k)},
lzJ(d){var x=0,w=B.ar(y.H),v,u,t,s
var $async$lzJ=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:t=new B.al(null,y.dc)
s=d.c
s.toString
v=d.a.c.b.b
u=new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen")
x=2
return B.ae(A.m9Y(new A.lzL(d,t),new A.lzM(d,t),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),s,u,y.y),$async$lzJ)
case 2:if(f===!0&&d.c!=null){s=d.c
s.toString
E.mZr(s,new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null)}return B.ap(null,w)}})
return B.aq($async$lzJ,w)},
nPq(d){return new A.lzN(d)},
oAq(a9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null,i="Fieldwork Studio",h="Theme",g="\u0627\u0644\u0645\u0638\u0647\u0631",f="Erscheinungsbild",e="System",d="\u0627\u0644\u0646\u0638\u0627\u0645",a0="\u30b7\u30b9\u30c6\u30e0",a1="Anzeigedichte",a2="Standard",a3="Weekly target",a4="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",a5="Wochenziel",a6=a9.a.c.b,a7=B.d(new D.e(a6.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),a8=y.p
a7=E.aXq(B.a([a9.gxa()],a8),j,a7)
x=a9.a.c
w=B.d(new D.e(x.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j)
x=x.cW("maya")
v=B.d(a9.a.c.cW("maya"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j)
u=a9.a.c.b.b
w=E.WK(B.a([E.HN(!1,j,new E.WG(x,30,j,j),j,!1,j,j,B.d(new D.e(u).j(i,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",i),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),v,j),E.HN(!0,j,AV.G2,new A.lzX(a9),!1,!1,j,j,B.d(new D.e(u).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),j)],a8),w,j,j)
u=B.a([],a8)
x=a9.c
x.toString
if(B.a2(x,C.ab,y.w).w.a.a<600){x=a9.c
x.toString
x=B.S(x,C.z)
x=x==null?j:x.gR()
x=(x==null?C.w:x).Z(1)>1.4}else x=!1
v=a9.a
t=a6.a
if(x){x=new D.e(v.c.b.b).j(h,g,"\u30c6\u30fc\u30de",f)
v=B.a([],y.K)
for(s=y.Y,r=0;r<3;++r){q=L.iw[r]
p=new D.e(a9.a.c.b.b)
v.push(new E.ql(q,new B.N([p.j(e,d,a0,e),p.j("Light","\u0641\u0627\u062a\u062d","\u30e9\u30a4\u30c8","Hell"),p.j("Dark","\u062f\u0627\u0643\u0646","\u30c0\u30fc\u30af","Dunkel")][q.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),s))}u.push(E.aXG(v,x,new A.lzY(a6),t,y.h))}else{x=v.c.b.b
v=B.d(new D.e(x).j(h,g,"\u30c6\u30fc\u30de",f),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j)
x=new D.e(x).j(h,g,"\u30c6\u30fc\u30de",f)
s=B.a([],y.A)
for(p=y.q,r=0;r<3;++r){q=L.iw[r]
o=new D.e(a9.a.c.b.b)
s.push(new E.qP(q,new B.N([o.j(e,d,a0,e),o.j("Light","\u0641\u0627\u062a\u062d","\u30e9\u30a4\u30c8","Hell"),o.j("Dark","\u062f\u0627\u0643\u0646","\u30c0\u30fc\u30af","Dunkel")][q.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),p))}C.d.D(u,B.a([new E.MV(v,!0,j,j),E.eA_(j,new A.lzZ(a6),s,x,t,y.h)],a8))}x=a9.a.c.b.b
v=new D.e(x).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
t=a6.d
if(t==null)t=0
s=y.G
x=B.a([new E.ql(0,B.d(new D.e(x).j(e,d,a0,e),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),s)],y.ae)
for(p=[1,1.5,2],r=0;r<3;++r){n=p[r]
o=new D.e(a9.a.c.b.b)
m=o.dI(C.i.a2(n*100))
l=m+"%"
x.push(new E.ql(n,new B.N(o.j(l,m+"\u066a",l,m+"\xa0%"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),s))}u.push(E.aXG(x,v,new A.lA_(a6),t,y.cb))
x=new D.e(a9.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache")
v=a6.b
t=B.a([],y.r)
for(s=y.x,r=0;r<4;++r){k=H.i7[r]
t.push(new E.ql(k,new B.N(k.c,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),s))}u.push(E.aXG(t,x,new A.lA0(a6),v,y.aV))
u.push(new E.MV(B.d(new D.e(a9.a.c.b.b).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6",a1),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),!0,j,j))
x=a9.a.c.b.b
v=new D.e(x).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6",a1)
t=a6.c
s=y.V
u.push(E.eA_(j,new A.lA1(a6),B.a([new E.qP(!1,B.d(new D.e(x).j(a2,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",a2),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),s),new E.qP(!0,B.d(new D.e(x).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),s)],y.a),v,t,y.y))
u=E.FH(B.h(u,C.k,j,C.b,C.j,10,C.c),!1,j,j,j,j)
t=a9.a.c.b.b
v=B.d(new D.e(t).j(a3,a4,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a5),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j)
s=a6.e
s=E.FH(B.h(B.a([new E.MV(v,!0,j,j),B.Q(E.npH(new A.lA2(a9),j,60,5,new A.lA3(a6),new D.e(t).j(a3,a4,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a5),1,s/60),j,j)],a8),C.k,j,C.b,C.j,8,C.c),!1,j,j,j,j)
t=a9.a.c.b.b
v=B.d(new D.e(t).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j)
return A.aXE(new B.a7(C.N,j,1,new B.t(AU.jW,B.h(B.a([w,u,s,E.WK(B.a([E.HN(!1,j,j,j,!1,j,j,j,B.d(new D.e(t).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),j)],a8),v,j,j)],a8),C.k,j,C.b,C.j,15,C.c),j),j),j,!0,a7)},
oCK(d){var x=null,w=d.a.c.b.b,v=B.d(new D.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
v=E.aXq(B.a([d.Te(Ax.ow,new D.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),d.gip()),new I.co(d.gxa(),d.z)],y.p),x,v)
return A.aXE(d.jR(new A.lN2(d)),x,!0,v)},
oC0(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h=d.c
h.toString
h=E.c5(h)
x=(h==null?$.c2():h).a
h=d.c
h.toString
h=E.c5(h)
w=(h==null?$.c2():h).b
h=d.a.c
v=h.z.a[4]
u=h.jk("maya")
h=u==null
t=!h&&v!=null
s=d.a.c.gj6()
r=B.aM(s).l("aU<1>")
q=B.aL(new B.aU(s,new A.lHa(v),r),r.l("b7.E"))
s=new A.lHc(d,t,q)
r=new A.lHf(d,v,w,x)
p=E.qQ(x,x.k1,10)
if(d.a.c.b.b===H.ao)o=0
else{o=d.c
o.toString
o=B.S(o,C.z)
o=o==null?i:o.gR()
o=(o==null?C.w:o).Z(2)}o=B.eB(new E.pD(t,9,i,Ao.ny),new B.p(0,o),!0)
n=d.a
n=t?new D.e(n.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(n.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
m=x.k2
l=y.p
n=F.C(B.a([o,new F.au(1,C.R,B.d(n,Aq.m7,i,i,i,i,i,i,i,i,w.r.u(m),i,i,i,i,i),i)],l),C.h,i,C.b,C.j,8,i,i)
h=h?i:u.a
o=v==null
k=d.a
if(o)r=r.$1(k.c.a.e.$0())
else{k=k.c.jw(C.eI)
k=O.lm(new A.lHb(r),d.a.c.a.e.$0(),k,y.k)
r=k}r=B.a([n,new A.cjb(h,r,i)],l)
if(!o)r.push(B.d(new D.e(d.a.c.b.b).on(v.a),i,i,i,i,i,i,i,i,i,w.e.u(m),i,i,i,i,i))
h=B.h(r,C.v,i,C.b,C.j,5,C.c)
r=B.a([],l)
if(t){o=d.a.c
r.push(E.HM(!1,B.d(new D.e(o.b.b).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),G.dDa,Y.hG,o.gop()))}if(t){if(q.length===0)s=i
r.push(E.jw(B.d(new D.e(d.a.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,!1,Y.i_,s))}else{if(q.length===0)s=i
r.push(E.HM(!1,B.d(new D.e(d.a.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),A4.aCp,Y.hG,s))}j=t?Am.tq(C.d.gai(r),i,i,6,C.d.gb5(r),8):F.C(B.a([F.R(C.d.gcL(r),1)],l),C.h,i,C.b,C.j,0,i,i)
s=d.a
if(t){s=s.c.b.b
s=D.aW(u.b,s)}else s=new D.e(s.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
s=B.a([B.d(s,i,i,i,i,i,i,i,i,i,w.b,i,i,i,i,i)],l)
if(t)s.push(B.d(d.a.c.c4(u.d),i,i,i,i,i,i,i,i,i,w.e,i,i,i,i,i))
else if(q.length===0)s.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),i,i,i,i,i,i,i,i,i,w.e,i,i,i,i,i))
return B.h(B.a([new E.jn(p,new B.n(A3.f3,h,i),An.lb),B.h(s,C.v,L.jg,C.b,C.j,4,C.c),j],l),C.k,i,C.cU,C.j,12,C.c)},
oBn(d,e){var x,w,v,u,t=null,s=d.c
s.toString
s=E.c5(s)
if(s==null)s=$.c2()
x=d.a.c
w=x.z.a[4]
w=w==null?t:w.b
v=e.a
u=w===v
x=B.a([D.aW(e.b,x.b.b),x.c4(e.d)],y.s)
if(u)x.push(new D.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"))
return N.bA(t,!1,new A.lEc(e,s.a,d,u),e.y,t,!0,t,!0,t,t,!1,new I.aw("plan-"+v,y.O),!0,C.r,!1,t,t,t,new A.lEd(d,e),t,K.el,!1,t,C.d.aC(x,", "),t,t,t,t)},
nPK(d,e,f,g,h){var x,w=null,v=d.c
v.toString
v=E.c5(v)
x=(v==null?$.c2():v).b
v=B.d(f,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return B.h(B.a([new E.a1Z(v,w,w,w),E.FH(h.length===0?B.d(g,w,w,w,w,w,w,w,w,w,x.d,w,w,w,w,w):new I.a5(new A.lFh(x,e,h,d),w),!1,w,w,w,w)],y.p),C.k,w,C.b,C.j,0,C.c)},
evi(d,e,f,g){var x,w,v,u,t=null,s=d.q(y.D)
s=B.bd(t,t,t,t,t,t,t,t,t,(s==null?C.bt:s).w.I(f),e)
x=d.q(y.I).w
w=B.cX(d)
v=B.S(d,C.z)
v=v==null?t:v.gR()
u=B.cx(t,w,t,t,s,C.W,x,t,v==null?C.w:v,C.Q)
u.jZ(g)
s=u.b
x=s.c
s=s.a.c.gaV()
u.m()
return new B.E(x,s)},
oNR(d,e,f){var x,w,v,u
if(d.length<3)return d
x=Math.abs(d[1].b-d[0].b)
w=x<=0?1:C.q.G(C.i.ca(e/x),1,d.length)
v=B.a([],f.l("o<+(0,r)>"))
for(u=0;u<d.length;++u)if(C.q.a5(u,w)===0)v.push(d[u])
return v},
mXF(d){var x=0,w=B.ar(y.l),v
var $async$mXF=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.nYj(),$async$mXF)
case 3:v=new A.bQq(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mXF,w)},
nji(d){return Ae.zF(new A.mbe(d),C.ac,null,C.ac,y.H)},
cid:function cid(d,e,f){this.c=d
this.d=e
this.a=f},
c_5:function c_5(){var _=this
_.e=_.d=$
_.c=_.a=null},
iDR:function iDR(d){this.a=d},
iDS:function iDS(d){this.a=d},
iEq:function iEq(d){this.a=d},
iEr:function iEr(d){this.a=d},
iJn:function iJn(d){this.a=d},
iJ0:function iJ0(d,e){this.a=d
this.b=e},
iHh:function iHh(d){this.a=d},
iH6:function iH6(d,e){this.a=d
this.b=e},
iH7:function iH7(d,e){this.a=d
this.b=e},
iH8:function iH8(d,e){this.a=d
this.b=e},
iH9:function iH9(d,e){this.a=d
this.b=e},
iHa:function iHa(d,e){this.a=d
this.b=e},
iHb:function iHb(d,e){this.a=d
this.b=e},
iHc:function iHc(d,e){this.a=d
this.b=e},
iHd:function iHd(d,e){this.a=d
this.b=e},
iHf:function iHf(d,e){this.a=d
this.b=e},
iHg:function iHg(d,e){this.a=d
this.b=e},
cj8:function cj8(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
lz1:function lz1(d){this.a=d},
dtr:function dtr(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
keG:function keG(d){this.a=d},
keY:function keY(d){this.a=d},
jeE:function jeE(d){this.a=d},
jeD:function jeD(d){this.a=d},
jeC:function jeC(d){this.a=d},
jeB:function jeB(d){this.a=d},
jef:function jef(d){this.a=d},
jee:function jee(d){this.a=d},
jed:function jed(d,e){this.a=d
this.b=e},
jeb:function jeb(){},
jea:function jea(d,e){this.a=d
this.b=e},
je9:function je9(d,e){this.a=d
this.b=e},
jec:function jec(d){this.a=d},
je_:function je_(d){this.a=d},
jdZ:function jdZ(d){this.a=d},
je0:function je0(d){this.a=d},
je1:function je1(d){this.a=d},
jdY:function jdY(){},
je2:function je2(d,e){this.a=d
this.b=e},
jdX:function jdX(d){this.a=d},
je3:function je3(d,e){this.a=d
this.b=e},
jdW:function jdW(d){this.a=d},
je4:function je4(d,e,f){this.a=d
this.b=e
this.c=f},
jeh:function jeh(d,e){this.a=d
this.b=e},
jei:function jei(d,e){this.a=d
this.b=e},
je5:function je5(d,e){this.a=d
this.b=e},
jdR:function jdR(d){this.a=d},
jdS:function jdS(){},
jdT:function jdT(d,e,f){this.a=d
this.b=e
this.c=f},
jdQ:function jdQ(d,e,f){this.a=d
this.b=e
this.c=f},
jdU:function jdU(d,e){this.a=d
this.b=e},
jdV:function jdV(d,e){this.a=d
this.b=e},
jdP:function jdP(d,e){this.a=d
this.b=e},
jdO:function jdO(d,e){this.a=d
this.b=e},
je7:function je7(d){this.a=d},
je6:function je6(d,e){this.a=d
this.b=e},
je8:function je8(d,e,f){this.a=d
this.b=e
this.c=f},
jez:function jez(d){this.a=d},
jeg:function jeg(){},
jeA:function jeA(d){this.a=d},
jey:function jey(d,e){this.a=d
this.b=e},
jeu:function jeu(d,e){this.a=d
this.b=e},
jes:function jes(d,e,f){this.a=d
this.b=e
this.c=f},
jeo:function jeo(d,e){this.a=d
this.b=e},
jen:function jen(d,e){this.a=d
this.b=e},
jep:function jep(d,e){this.a=d
this.b=e},
jem:function jem(d,e){this.a=d
this.b=e},
jeq:function jeq(d,e){this.a=d
this.b=e},
jel:function jel(d,e){this.a=d
this.b=e},
jer:function jer(d,e){this.a=d
this.b=e},
jek:function jek(d,e){this.a=d
this.b=e},
jex:function jex(d,e){this.a=d
this.b=e},
jev:function jev(d,e){this.a=d
this.b=e},
jew:function jew(d,e,f){this.a=d
this.b=e
this.c=f},
jet:function jet(d){this.a=d},
m2S:function m2S(d){this.a=d},
maV:function maV(d,e){this.a=d
this.b=e},
maW:function maW(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
man:function man(d,e){this.a=d
this.b=e},
mao:function mao(d){this.a=d},
lA5:function lA5(d,e){this.a=d
this.b=e},
lA4:function lA4(d,e){this.a=d
this.b=e},
lzH:function lzH(d){this.a=d},
lzI:function lzI(d,e){this.a=d
this.b=e},
lzG:function lzG(d){this.a=d},
lzF:function lzF(d,e){this.a=d
this.b=e},
lzE:function lzE(d){this.a=d},
lzN:function lzN(d){this.a=d},
lzM:function lzM(d,e){this.a=d
this.b=e},
lzL:function lzL(d,e){this.a=d
this.b=e},
lzK:function lzK(d,e){this.a=d
this.b=e},
lzX:function lzX(d){this.a=d},
lzW:function lzW(d){this.a=d},
lzO:function lzO(d){this.a=d},
lzP:function lzP(d){this.a=d},
lzY:function lzY(d){this.a=d},
lzV:function lzV(d,e){this.a=d
this.b=e},
lzZ:function lzZ(d){this.a=d},
lzU:function lzU(d,e){this.a=d
this.b=e},
lA_:function lA_(d){this.a=d},
lzT:function lzT(d,e){this.a=d
this.b=e},
lA0:function lA0(d){this.a=d},
lzS:function lzS(d,e){this.a=d
this.b=e},
lA1:function lA1(d){this.a=d},
lzR:function lzR(d,e){this.a=d
this.b=e},
lA2:function lA2(d){this.a=d},
lA3:function lA3(d){this.a=d},
lzQ:function lzQ(d,e){this.a=d
this.b=e},
aTA:function aTA(d,e){this.c=d
this.a=e},
c_y:function c_y(){this.d=$
this.c=this.a=null},
iNq:function iNq(d){this.a=d},
iNa:function iNa(d){this.a=d},
iMC:function iMC(d,e){this.a=d
this.b=e},
iNb:function iNb(d){this.a=d},
iMB:function iMB(d,e){this.a=d
this.b=e},
iNc:function iNc(d){this.a=d},
iMA:function iMA(d,e){this.a=d
this.b=e},
lN2:function lN2(d){this.a=d},
lM3:function lM3(d){this.a=d},
lLH:function lLH(){},
lLI:function lLI(d){this.a=d},
lLJ:function lLJ(d,e){this.a=d
this.b=e},
lLK:function lLK(d){this.a=d},
lMd:function lMd(){},
lHa:function lHa(d){this.a=d},
lHc:function lHc(d,e,f){this.a=d
this.b=e
this.c=f},
lHe:function lHe(d,e){this.a=d
this.b=e},
lHd:function lHd(d,e){this.a=d
this.b=e},
lHf:function lHf(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lHb:function lHb(d){this.a=d},
lEd:function lEd(d,e){this.a=d
this.b=e},
lEc:function lEc(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lFh:function lFh(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lFi:function lFi(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lFj:function lFj(){},
cjb:function cjb(d,e,f){this.c=d
this.d=e
this.a=f},
ekj:function ekj(d,e){var _=this
_.d=$
_.cp$=d
_.al$=e
_.c=_.a=null},
eok:function eok(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
lUc:function lUc(d){this.a=d},
lUa:function lUa(d,e){this.a=d
this.b=e},
lU5:function lU5(d,e,f){this.a=d
this.b=e
this.c=f},
lU6:function lU6(){},
lU7:function lU7(d,e){this.a=d
this.b=e},
lU8:function lU8(){},
lU9:function lU9(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
dqL:function dqL(d,e,f){this.c=d
this.d=e
this.a=f},
iw2:function iw2(d){this.a=d},
ivU:function ivU(){},
ivV:function ivV(d,e){this.a=d
this.b=e},
ivW:function ivW(){},
ivX:function ivX(){},
iw1:function iw1(d){this.a=d},
ivY:function ivY(d,e,f){this.a=d
this.b=e
this.c=f},
ivZ:function ivZ(){},
iw0:function iw0(d,e){this.a=d
this.b=e},
iw_:function iw_(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k
_.x=l
_.y=m
_.z=n
_.Q=o
_.as=p},
brc:function brc(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
lZO:function lZO(){},
lZw:function lZw(d){this.a=d},
lZe:function lZe(d){this.a=d},
lZf:function lZf(d){this.a=d},
lZg:function lZg(d){this.a=d},
m_u:function m_u(d,e){this.a=d
this.b=e},
lY7:function lY7(d){this.a=d},
lXT:function lXT(d){this.a=d},
lWF:function lWF(d){this.a=d},
lWD:function lWD(d){this.a=d},
lWE:function lWE(d){this.a=d},
lWG:function lWG(d,e,f){this.a=d
this.b=e
this.c=f},
bQq:function bQq(d,e){this.c=d
this.a=e},
d8d:function d8d(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
hHP:function hHP(d){this.a=d},
hHR:function hHR(d){this.a=d},
hI0:function hI0(d){this.a=d},
hHv:function hHv(d){this.a=d},
hHb:function hHb(d){this.a=d},
hHw:function hHw(d){this.a=d},
hHa:function hHa(d){this.a=d},
hHu:function hHu(d,e){this.a=d
this.b=e},
hHc:function hHc(d){this.a=d},
hHd:function hHd(d){this.a=d},
mbe:function mbe(d){this.a=d},
cln:function cln(d,e){this.c=d
this.a=e},
cpC:function cpC(){},
aXE(d,e,f,g){return new E.QF(d,g,e,f,null)},
n65(d,e,f,g,h,i,j){return new E.QG(g,i,j,d,h,!0,e,null,null,f,null)}},Aa,I,A_,Ab,T,Ac,Ad,Ae,G,D,O,Af,L,Ag,U,A0,Ah,Ai,P,H,E,A1,Aj,V,W,Q,Ak,A2,Al,Am,X,An,A3,Ao,Ap,Aq,Y,Ar,A4,As,At,Z,N,Au,Av,R,S,A5,Aw,Ax,Ay,Az,AA,AB,AC,AD,AE,AF,AG,AH,AI,AJ,A6,AK,A7,AL,K,AM,F,M,AN,AO,AP,AQ,AR,AS,AT,AU,AV,AW,AX,AY,AZ,B_,B0,B1,B2,B3,B4,B5,B6,A8,A9
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[31],A)
Aa=c[371]
I=c[361]
A_=c[614]
Ab=c[1001]
T=c[360]
Ac=c[769]
Ad=c[1011]
Ae=c[354]
G=c[990]
D=c[245]
O=c[240]
Af=c[185]
L=c[989]
Ag=c[389]
U=c[192]
A0=c[279]
Ah=c[386]
Ai=c[221]
P=c[331]
H=c[986]
E=c[57]
A1=c[519]
Aj=c[314]
V=c[352]
W=c[456]
Q=c[220]
Ak=c[992]
A2=c[284]
Al=c[991]
Am=c[178]
X=c[210]
An=c[1021]
A3=c[692]
Ao=c[1018]
Ap=c[355]
Aq=c[1019]
Y=c[1020]
Ar=c[1003]
A4=c[1015]
As=c[942]
At=c[997]
Z=c[366]
N=c[347]
Au=c[171]
Av=c[900]
R=c[330]
S=c[372]
A5=c[75]
Aw=c[217]
Ax=c[1017]
Ay=c[995]
Az=c[993]
AA=c[994]
AB=c[725]
AC=c[996]
AD=c[1007]
AE=c[254]
AF=c[1012]
AG=c[894]
AH=c[263]
AI=c[1010]
AJ=c[624]
A6=c[308]
AK=c[1009]
A7=c[1002]
AL=c[209]
K=c[364]
AM=c[302]
F=c[359]
M=c[381]
AN=c[117]
AO=c[275]
AP=c[236]
AQ=c[1013]
AR=c[1014]
AS=c[228]
AT=c[1008]
AU=c[432]
AV=c[1016]
AW=c[201]
AX=c[335]
AY=c[1004]
AZ=c[1005]
B_=c[1006]
B0=c[465]
B1=c[711]
B2=c[999]
B3=c[513]
B4=c[998]
B5=c[637]
B6=c[1000]
A8=c[311]
A9=c[383]
A.aXu.prototype={
h(d){var x,w=this,v=null,u=E.c5(d)
if(u==null)u=$.c2()
x=u.a
return P.qA(!1,w.c,v,new A.eyd(w,u,x),new A.eye(w),v,new A.eyf(u,x),new A.eyg(w),new A.eyh(),320,v,v,v,v)}}
A.cid.prototype={
p(){return new A.c_5()}}
A.c_5.prototype={
aL(){var x,w,v,u,t,s=this
s.aP()
x=s.a.c.a.c
w=x.as
v=w==null?null:w.b
w=v==null
if(w)u=""
else{u=x.b.b
u=D.aW(v.b,u)}t=$.a4()
s.d!==$&&B.dY()
s.d=new F.cC(new B.dD(u,C.cK,C.bF),t)
if(w)x=""
else{x=x.b.b
x=D.aW(v.c,x)}s.e!==$&&B.dY()
s.e=new F.cC(new B.dD(x,C.cK,C.bF),t)},
m(){var x,w=this.d
w===$&&B.q()
x=$.a4()
w.k1$=x
w.id$=0
w=this.e
w===$&&B.q()
w.k1$=x
w.id$=0
this.S()},
chY(){var x=this,w=null,v=x.a
if(v.c.a.c.jG(v.d).length===0)return E.btL(w,w,B.d(new D.e(x.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
v=x.a
return new O.qI(v.c.a.c,v.d,new A.iDR(x),new A.iDS(x),L.lt,w)},
b5F(){return new AL.t6(new A.iEq(this),new A.iEr(this),null)},
cd(){var x=0,w=B.ar(y.H),v=this
var $async$cd=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cH(),$async$cd)
case 2:if(e&&v.c!=null)v.a.c.a.c.fh(null)
return B.ap(null,w)}})
return B.aq($async$cd,w)},
h(d){return new B.bv(new A.iJn(this),null,this.a.c.a.c,null)}}
A.cj8.prototype={
h(d){var x=null,w=this.c,v=this.d
return B.h(B.a([new E.MV(B.d(w,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!0,x,x),E.npX(new A.lz1(this),w,new N.ew(C.q.cs(v,60),C.q.a5(v,60),0))],y.p),C.v,x,C.b,C.j,5,C.c)}}
A.dtr.prototype={
h(d){var x=this.d.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),w=this.c,v=w.b,u=B.U(2020,1,1,0,0,0,0),t=B.U(2040,12,31,0,0,0,0)
return E.npF($.dl(),this.e,u,x,t,w.gqF(),v.f)}}
A.aTA.prototype={
p(){return new A.c_y()}}
A.c_y.prototype={
gc_(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dl()
v=O.ui(x.i(0,B.U(B.an(w),B.av(w),B.aF(w)+(1-B.b5(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gc_()
x.k1$=$.a4()
x.id$=0
this.S()},
h(d){return new B.bv(new A.iNq(this),null,this.gc_(),null)}}
A.cjb.prototype={
p(){return new A.ekj(null,null)}}
A.ekj.prototype={
grA(){var x,w=this,v=w.d
if(v===$){x=B.cS(null,null,0,null,1,1,w)
w.d!==$&&B.aK()
w.d=x
v=x}return v},
an(d){var x,w,v=this
v.ar(d)
if(v.a.c!=d.c){x=v.c
x.toString
x=N.bS(x)===K.aa}else x=!1
if(x){x=v.grA()
x.st(0.35)
w=v.c
w.toString
w=E.c5(w);(w==null?$.c2():w).z.d.aAP(x,1)}},
h(d){return new B.de(this.grA(),!1,this.a.d,null)},
m(){this.grA().m()
this.bxs()}}
A.eok.prototype={
h(d){return new I.a5(new A.lUc(this),null)},
chZ(a2,a3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=null,h="Open tasks",g="\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629",f="Offene Aufgaben",e="Hours this week",d="\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639",a0="Stunden diese Woche",a1=E.c5(a2)
if(a1==null)a1=$.c2()
x=a1.b
w=a1.a.k2
v=x.a.u(w)
u=j.c
t=u.aW(j.e)
s=(a3.b-10)/2
r=s>=150?16:10
q=s-2*r
p=u.dI(j.d)
o=x.r.u(w)
x=y.s
w=y.Z
n=new B.b2(B.a([u.j(h,g,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",f),u.j(e,d,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",a0)],x),new A.lU5(a2,o,q),w).bT(0,new A.lU6())
m=B.a([p],x)
C.d.D(m,B.a(t.split(" "),x))
l=new B.b2(m,new A.lU7(a2,v),w).bT(0,new A.lU8())
x=new A.lU9(a1,r,n,o,q>l?q:l,v)
k=new A.dqL(u,j.f,i)
w=y.p
w=B.a([R.lT(i,B.a([new R.fu(i,i,B.a([x.$3("tasks",u.j(h,g,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",f),p),A1.iF,new A5.aOB(S.m5,x.$3("hours",u.j(e,d,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",a0),t),i)],w))],y.S),G.e3J,S.dC,S.a0n)],w)
if(a3.d<1/0)w.push(F.R(k,1))
else{x=B.S(a2,C.z)
x=x==null?i:x.gR()
w.push(new B.u(i,108*C.i.G((x==null?C.w:x).Z(1),1,2),k,i))}return B.h(w,C.k,i,C.b,C.j,10,C.c)}}
A.dqL.prototype={
h(d){return new I.a5(new A.iw2(this),null)},
chX(a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1=this,a2=null,a3=E.c5(a4)
if(a3==null)a3=$.c2()
x=a3.a
w=x.k2
v=x.k1
u=x.cy
if(v.cT()>0.4)u=Au.rK(u,B.a([v],y.bT),3)
t=a3.b.r.u(w.C(0.78))
v=$.dl()
s=B.U(B.an(v),B.av(v),B.aF(v)+(1-B.b5(v)),0,0,0,0)
v=B.a([],y.g)
for(r=0;r<7;++r)v.push(B.U(B.an(s),B.av(s),B.aF(s)+r,0,0,0,0))
q=C.d.eh(v,new A.ivU())
p=a1.c
o=y.cd
n=o.l("cp.E")
m=B.aL(new B.b2(v,p.gcKO(),o),n)
l=new B.b2(m,new A.ivV(a4,t),B.aM(m).l("b2<1,r>")).bT(0,new A.ivW())
k=A.evi(a4,p.dI(0),t,1/0).b
j=a1.d
i=C.d.aM(j,0,new A.ivX())
h=new A.iw1(a1)
g=N.Tq(1,!0,i/60,0,0,a5).C4(N.T(a4),a5)
f=new B.b2(g,new A.ivY(a4,h,t),B.aM(g).l("b2<1,r>")).bT(0,new A.ivZ())+8
g=p.j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche")
o=B.aL(new B.b2(v,p.gcKK(),o),n)
p=p.j("Hours logged","\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Stunden")
n=B.a([],y.e)
for(j=I.a_(j,0,y.bL),e=J.O(j.a),j=j.b,d=new I.a0(e,j);d.B();){a0=d.c
a0=a0>=0?new B.v(j+a0,e.gF()):B.M(B.Z())
n.push(new N.cF(a0.a,a0.b/60))}return N.kR(!1,new A.iw_(a1,x,i,k,t,w,f,q,u,l,m,v,a3),o,C.y,a2,new A.iw0(a1,v),h,K.bI,a2,a2,a2,new B.af(12+f,10+k/2,12,12+k),K.hi,g,a2,B.a([new N.dd(p,n)],y.aa),a5,a2,K.eP,!0,a2)}}
A.brc.prototype={
gfi(){var x=this.d
return x===$?this.d=Af.zI(new A.lZO()):x},
m(){var x=this.f
x.k1$=$.a4()
x.id$=0
this.S()},
cH(){var x=0,w=B.ar(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$cH=B.as(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.as
if((p==null?null:p.ghS())!==!0){v=!0
x=1
break}if(r.r){v=!1
x=1
break}r.r=!0
u=3
p=r.c
p.toString
x=6
return B.ae(E.mZm(new A.lZw(r),p,y.y),$async$cH)
case 6:q=e
p=!1
if(r.c!=null)if(q!=null)p=!q||r.a.c.jz()
v=p
s=[1]
x=4
break
s.push(5)
x=4
break
case 3:s=[2]
case 4:u=2
r.r=!1
x=s.pop()
break
case 5:case 1:return B.ap(v,w)
case 2:return B.ao(t.at(-1),w)}})
return B.aq($async$cH,w)},
bv(d){return this.bmc(d)},
bmc(d){var x=0,w=B.ar(y.H),v,u=this,t
var $async$bv=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(u.cH(),$async$bv)
case 3:if(!f||u.c==null){x=1
break}t=u.a.c
x=t.as!=null?4:5
break
case 4:t.fh(null)
x=6
return B.ae($.aE.gpl(),$async$bv)
case 6:case 5:if(u.c!=null)u.a.c.fd(d)
case 1:return B.ap(v,w)}})
return B.aq($async$bv,w)},
dt(d){return this.cGD(d)},
cGD(d){var x=0,w=B.ar(y.H),v,u=this,t
var $async$dt=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:t=u.a.c.as
t=t==null?null:t.b.a
if(t===d.a){x=1
break}x=3
return B.ae(u.cH(),$async$dt)
case 3:if(f&&u.c!=null)u.a.c.fh(d)
case 1:return B.ap(v,w)}})
return B.aq($async$dt,w)},
UO(){var x=this,w=x.a.c,v=!1
if(w.f)if(w.r===H.d7){w=w.as
w=(w==null?null:w.ghS())===!0&&x.a.c.jz()}else w=v
else w=v
if(w){Ai.wp()
w=x.gfi()
v=x.c
v.toString
w=$.aE.CW$.x.v(0,w.c)
if(w==null)w=v
E.mZr(w,new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),null,null)}},
eb(){var x=0,w=B.ar(y.H),v=this,u
var $async$eb=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bv(H.bj),$async$eb)
case 2:if(v.c!=null&&v.a.c.r===H.bj){u=v.a.c
u.fd(H.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$eb,w)},
i5(){var x,w,v,u,t,s,r,q=this,p=null,o=q.a.c
if(!o.f||q.r||o.CW!=null)return
x=q.c
x.toString
o=new D.e(o.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
w=B.a([],y.c)
for(v=0;v<4;++v){u=H.bJ[v]
t=new D.e(q.a.c.b.b)
w.push(new P.bV([t.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u.a],p,p,new A.m_u(q,u),p,C.ap,p,!0,p))}w.push(new P.bV(new D.e(q.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),p,p,A.nPq(q),p,C.ap,p,!0,p))
w.push(new P.bV(new D.e(q.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),p,p,q.gip(),p,C.ap,p,!0,p))
t=q.a.c
if(t.as!=null){t=new D.e(t.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
s=q.c
s.toString
r=U.et()
w.push(new P.bV(t,p,p,q.gUN(),p,C.ap,A0.id(s,new B.cG(C.cT,!U.et(),!1,!1,r,C.aO),!0),!0,p))}E.o3d(w,x,o)},
Te(d,e,f){var x=null
return E.npY(E.K4(B.b6(d,x,x,x,x,x,x,x,x,x,x,17,x,x),f,x,e,x),e)},
gxa(){var x,w,v,u=this,t="Commands",s=u.c
s.toString
s=B.a2(s,C.ab,y.w).w
x=u.gkT()
w=u.a
if(s.a.a<600)s=u.Te(A_.h3,new D.e(w.c.b.b).j(t,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),x)
else{s=new D.e(w.c.b.b).j(t,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=U.et()
x=u.Te(Al.r6,s+"  "+A0.id(w,new B.cG(C.f8,!U.et(),!1,!1,v,C.aO),!0),x)
s=x}return s},
jR(d){var x,w,v,u,t,s=null,r=this.a.c
switch(r.y.a){case 1:r=d.$0()
break
case 2:x=r.b.b
w=B.d(new D.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
v=B.d(new D.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
w=E.npQ(B.a([E.jw(B.d(new D.e(x).j("Retry","\u0625\u0639\u0627\u062f\u0629 \u0627\u0644\u0645\u062d\u0627\u0648\u0644\u0629","\u518d\u8a66\u884c","Erneut versuchen"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),s,!1,s,r.gdU())],y.p),v,Z.aij,w)
r=w
break
case 0:r=new D.e(r.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
u=J.kz(5,y.l)
for(t=0;t<5;++t)u[t]=G.b8J
r=B.J(s,s,s,E.FH(B.h(u,C.h,s,C.b,C.j,12,C.c),!1,s,s,s,s),!1,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,r,s,s,!0,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s)
break
default:r=s}return r},
h(d){return new B.bv(new A.lY7(this),null,this.a.c,null)},
ci_(d){var x,w,v,u,t=this,s=null,r=t.a.c.as,q=B.a([],y.T)
for(x=0;x<4;++x){w=H.bJ[x]
v=new D.e(t.a.c.b.b)
u=w.a
q.push(new N.dU([v.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),v.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),v.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),v.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u],new B.c4(G.dOB[u],s,s,s,s,s,s,s,s,s,s,s,s,s),s,!0,s))}v=t.a.c.r
return AX.ur(B.J(s,s,s,d,!0,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s),new A.lWD(t),q,!1,s,s,s,new A.lWE(t),s,new A.lWF(t),v.a,r==null)}}
A.bQq.prototype={
p(){return new A.d8d(new B.al(null,y.t))}}
A.d8d.prototype={
gfw(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oF()
w=O.uy(x,v.a.c,$.o9e())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfw().m()
this.S()},
h(d){return new B.bv(new A.hHP(this),null,this.gfw().b,null)}}
A.cln.prototype={
p(){var x=null,w=y.z
return new A.brc(new B.al(x,y.bs),new F.cC(M.bv,$.a4()),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
A.cpC.prototype={
m(){var x=this,w=x.al$
if(w!=null)w.a4(x.gd1())
x.al$=null
x.S()},
bC(){this.bQ()
this.bR()
this.d2()}}
var z=a.updateTypes(["~(k0)","A(ha)","~()","bX<~>()","~(eS)","a5()","a1X(c)","abg(c,ck)","~(ew)","ka<l>(c,D)","abn<~>(b(c))","QF(c)","a0P(c,b?)","bv(c,e0)","abl(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j5))","aXA(c)","fg(c)","eH(c,D)","~(el)","~(ek)","hu(c,D)","hu(c)","b8(c,cC,~()?)","aTA(c)","CM(c,bV,Y<V>)","ho(c,b?)","~(ef)","l(r,ff)","aXu(c)","b(x,K5)","r(eW)","kh(c,eN)","~(en)","a22(b)","n(c,dU,hL)","b(c,hH)","x(vK)","abe(c,b?)","a21(dB)","k9<a8?>(c,b?)"])
A.eyh.prototype={
$3(d,e,f){return B.h(B.a([e,Ah.ar,f],y.p),C.k,null,C.b,C.f,0,C.c)},
$S:125}
A.eye.prototype={
$2(d,e){return new B.bv(new A.eyc(this.a,e),null,e.b,null)},
$S:z+13}
A.eyc.prototype={
$2(d,e){return new E.a0P(this.b,this.a.e,null)},
$S:z+12}
A.eyf.prototype={
$2(d,e){var x=null
return new B.n(Ag.a6G,B.d(N.dQ(e,B.cX(d)),x,x,x,x,x,x,e,x,x,this.a.b.r.u(this.b.as),x,x,x,x,x),x)},
$S:101}
A.eyd.prototype={
$1(d){var x=null,w=this.b,v=w.c
return new B.u(x,48+v.b*v.c,B.Q(B.d(this.a.f,x,x,x,x,x,x,x,x,x,w.b.d.u(this.c.as),x,x,x,x,x),x,x),x)},
$S:65}
A.eyg.prototype={
$3(d,e,f){var x=null,w=B.d(e.a,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),v=e.r
v=v==null?x:new E.aXB(v,x)
return E.QE(e.w,!1,w,x,f,x,v)},
$S:z+24}
A.iDR.prototype={
$2(d,e){var x=null,w=this.a.a.c.c
w.toString
w=E.c5(w)
return B.d(e,x,x,x,x,x,x,x,x,x,(w==null?$.c2():w).b.r,C.a1,x,x,x,x)},
$S:59}
A.iDS.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aW(t[5],u)
x=t[2]
w=x==="maya"?K.cf:K.eZ
x=v.cW(x)
v=t[0]
return E.obQ(null,e.c,x,w,t[3],u,v)},
$S:z+14}
A.iEq.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mk(x.d,d)},
$S:1}
A.iEr.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c,s=t.a.c.b.b
return F.C(B.a([F.R(E.a2_(x,!1,e,!0,x,x,x,x,x,new D.e(s).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,!1,x,x,new D.e(s).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x),1),t.Te(Ac.kZ,new D.e(s).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"),f)],y.p),C.cl,x,C.b,C.j,10,x,x)},
$S:z+22}
A.iJn.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bv(new A.iJ0(x,v),null,v,null)},
$S:11}
A.iJ0.prototype={
$2(b3,b4){var x,w,v,u,t,s,r,q,p,o=null,n="Estimate (minutes)",m="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",l="Sch\xe4tzung (Minuten)",k="Priority",j="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",i="Priorit\xe4t",h="Erledigt",g="Reminder",f="Erinnerung",e=this.b,d=e.b,a0=this.a,a1=d.a,a2=a0.a.c.a.c.jG(a1),a3=a0.a.c.a.c.x===H.h7,a4=B.a2(b3,C.ab,y.w).w.a.a>=600,a5=e.c?e.jl(new D.e(a0.a.c.a.c.b.b)):C.dE,a6=a0.a.c.a.c,a7=a6.b.b,a8=E.aXq(C.aC,a0.giv(),B.d(new D.e(a7).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)),a9=a3&&!a4?a0.b5F():o,b0=a6.x,b1=y.R,b2=y.p
b0=B.a([E.n67(!0,a6.gV3(),o,B.a([new E.qP(H.xY,B.d(new D.e(a7).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),b1),new E.qP(H.h7,B.d(new D.e(a7).pH(a2.length),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),b1)],y.B),b0,y.aC)],b2)
if(a3){e=B.a([a0.chY()],b2)
if(a4)e.push(a0.b5F())
C.d.D(b0,e)}else{a6=a0.a.c.c
a6.toString
a6=E.c5(a6)
a1=B.d(a1,o,o,o,o,o,o,o,o,o,(a6==null?$.c2():a6).b.r,o,o,o,o,o)
a6=new D.e(a0.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
a7=a0.d
a7===$&&B.q()
a6=E.a2_(o,!1,a7,!0,o,a5.v(0,"title"),o,o,o,o,o,o,a6,o,1,o,!1,new A.iH6(a0,e),o,o,o,o,o)
a7=a0.a.c.a.c.b.b
b1=new D.e(a7).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
x=a0.e
x===$&&B.q()
b1=E.a2_(o,!1,x,!0,o,o,o,o,o,o,o,o,b1,o,8,3,!1,new A.iH7(a0,e),o,o,o,o,o)
a7=new D.e(a7).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
x=y.s
w=B.a([],x)
for(v=0;v<3;++v)w.push(H.bh[v].a)
u=a0.a.c.a.c
t=y.N
w=E.n5Z(u.gkX(),o,o,a7,new A.iH8(e,d),w,!0,d.d,t)
u=u.b.b
a7=new D.e(u).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
u=new D.e(u).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
x=B.a([],x)
for(v=0;v<5;++v)x.push(H.bT[v].a)
s=a0.a.c.a.c
t=E.FH(B.h(B.a([a1,a6,b1,w,E.n5Z(s.gkU(),new D.e(s.b.b).j("No matching teammates","\u0644\u0627 \u064a\u0648\u062c\u062f \u0632\u0645\u0644\u0627\u0621 \u0645\u0637\u0627\u0628\u0642\u0648\u0646","\u4e00\u81f4\u3059\u308b\u30e1\u30f3\u30d0\u30fc\u306f\u3044\u307e\u305b\u3093","Keine passenden Teammitglieder"),u,a7,new A.iH9(e,d),x,!0,d.e,t)],b2),C.k,o,C.b,C.j,13,C.c),!1,o,o,o,o)
x=a0.a.c.a.c.b.b
a7=a5.v(0,"due")
u=new D.e(a0.a.c.a.c.b.b).j(n,m,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",l)
s=a5.v(0,"estimate")
w=C.q.G(d.r,5,480)
b1=a0.a.c.a.c.b.b
a6=new D.e(b1).j(n,m,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",l)
u=E.n6_(E.npR(new D.e(b1).j("Decrease","\u062a\u0642\u0644\u064a\u0644","\u6e1b\u3089\u3059","Verringern"),new D.e(b1).j("Increase","\u0632\u064a\u0627\u062f\u0629","\u5897\u3084\u3059","Erh\xf6hen"),480,5,new A.iHa(e,d),a6,5,w),s,o,u)
s=B.d(new D.e(b1).j(k,j,"\u512a\u5148\u5ea6",i),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
b1=new D.e(b1).j(k,j,"\u512a\u5148\u5ea6",i)
w=B.a([],y._)
for(a1=y.M,v=0;v<3;++v){r=L.j3[v]
a6=new D.e(a0.a.c.a.c.b.b)
w.push(new E.qP(r,new B.N([a6.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),a6.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),a6.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][r.a],o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),a1))}a1=E.eA_(!0,new A.iHb(e,d),w,b1,d.w,y.aw)
a6=B.d(new D.e(a0.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
b1=B.a([],b2)
for(w=d.x.a,v=0;v<3;++v){q=H.hP[v]
p=new D.e(a0.a.c.a.c.b.b)
b1.push(new E.abf(new B.N([p.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),p.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),p.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][q.a],o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),w.k(0,q),new A.iHc(e,q),o,o,o))}a1=E.FH(B.h(B.a([new A.dtr(e,new D.e(x),a7,o),u,new E.MV(s,!0,o,o),a1,new E.MV(a6,!0,o,o),A6.i3(b1,M.av,8,8)],b2),C.k,o,C.b,C.j,10,C.c),!1,o,o,o,o)
a6=a0.a.c.a.c.b.b
a7=d.z
a6=B.a([E.HN(!1,o,o,o,!1,o,o,o,B.d(new D.e(a6).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",h),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),E.crY(new A.iHd(e,d),new D.e(a6).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",h),!1,d.y)),E.HN(!1,o,o,o,!1,o,o,o,B.d(new D.e(a6).j(g,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",f),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),E.npV(new A.iHf(e,d),new D.e(a6).j(g,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",f),a7))],b2)
if(a7)a6.push(new B.n(A3.f3,new A.cj8(new D.e(a0.a.c.a.c.b.b).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),d.Q,new A.iHg(e,d),o),o))
a6=E.WK(a6,o,o,o)
e=e.ghS()?a0.a.c.gUN():o
C.d.D(b0,B.a([t,a1,a6,B.h(B.a([new B.a7(C.aK,o,o,E.HM(!1,B.d(new D.e(a0.a.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),o,o,e),o),G.fbY],b2),C.k,o,C.b,C.j,0,C.c)],b2))}return F.pL(!1,A.aXE(B.h(b0,C.k,o,C.b,C.j,14,C.c),a9,!0,a8),new A.iHh(a0),y.cM)},
$S:z+39}
A.iHh.prototype={
$2(d,e){if(!d)this.a.cd()},
$S:86}
A.iH6.prototype={
$1(d){return this.b.oS(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iH7.prototype={
$1(d){return this.b.oO(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iH8.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d)
x.W()
return null},
$S:1}
A.iH9.prototype={
$1(d){var x=this.a
x.b=this.b.ox(d)
x.W()
return null},
$S:1}
A.iHa.prototype={
$1(d){var x=this.a
x.b=this.b.oy(d)
x.W()
return null},
$S:2}
A.iHb.prototype={
$1(d){var x=this.a
x.b=this.b.oB(d)
x.W()
return null},
$S:z+32}
A.iHc.prototype={
$1(d){return this.a.n8(this.b)},
$S:3}
A.iHd.prototype={
$1(d){var x=this.a
x.b=this.b.n_(d===!0)
x.W()
return null},
$S:22}
A.iHf.prototype={
$1(d){var x=this.a
x.b=this.b.ng(d)
x.W()
return null},
$S:3}
A.iHg.prototype={
$1(d){var x=this.a
x.b=this.b.oD(d)
x.W()
return null},
$S:2}
A.lz1.prototype={
$1(d){return this.a.e.$1(d.a*60+d.b)},
$S:z+8}
A.keG.prototype={
$1(d){var x=null,w=this.a
return B.d(w.toUpperCase(),x,x,3,x,x,x,w,x,x,x,x,x,x,x,x)},
$S:35}
A.keY.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aW(C.i.a2(d))},
$S:4}
A.jeE.prototype={
$1(d){var x=this.a.e.gbc()
return x==null?null:x.iS()},
$S:96}
A.jeD.prototype={
$1(d){return A.nji(new A.jeC(this.a))},
$S:103}
A.jeC.prototype={
$1(d){var x=this.a
return new B.bv(new A.jeB(x),null,x.a.c,null)},
$S:136}
A.jeB.prototype={
$2(d,e){return A.otC(this.a,d)},
$S:11}
A.jef.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.vX(new A.jea(w,x),new A.jeb(),new A.jec(w),new A.jed(w,x),458,new A.jee(w),v,null,y.N)},
$S:z+9}
A.jee.prototype={
$1(d){if(d==null)this.a.a.c.fh(null)},
$S:63}
A.jed.prototype={
$1(d){var x=this.a
return x.gfi().rB(A.otA(x),this.b)},
$S:7}
A.jeb.prototype={
$1(d){return E.n63(d,null,y.H)},
$S:z+10}
A.jea.prototype={
$2(d,e){var x=this.a
return x.gfi().rn(new I.a5(new A.je9(x,e),null),this.b)},
$S:88}
A.je9.prototype={
$2(d,e){if(e.b<96)return C.an
return new A.cid(this.a,this.b,null)},
$S:9}
A.jec.prototype={
$1(d){var x,w=null,v=this.a,u=v.a.c,t=E.aXq(C.aC,w,B.d(new D.e(u.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
u=u.y===L.ep&&u.gjo().length!==0
v=v.a.c.b.b
x=B.d(new D.e(v).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return A.aXE(A.oER(AO.oY(E.btL(w,B.d(new D.e(v).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),x),!1,!1,!1,u)),w,!1,t)},
$S:z+11}
A.je_.prototype={
$1(d){var x=this.a.a.c
new A.jdZ(d).$1(x.c)
x.W()
return null},
$S:1}
A.jdZ.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.je0.prototype={
$0(){return this.a.a.c.oV()},
$S:0}
A.je1.prototype={
$0(){var x=this.a.a.c
new A.jdY().$1(x.c)
x.W()
return null},
$S:0}
A.jdY.prototype={
$1(d){return d.a=L.fl},
$S:z+0}
A.je2.prototype={
$0(){var x=this.a.a.c
new A.jdX(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.jdX.prototype={
$1(d){var x=B.aR(d.d,y.N)
x.aA(0,this.a)
return d.d=x},
$S:z+0}
A.je3.prototype={
$0(){var x=this.a.a.c
new A.jdW(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.jdW.prototype={
$1(d){var x=B.aR(d.e,y.N)
x.aA(0,this.a)
return d.e=x},
$S:z+0}
A.je4.prototype={
$0(){var x,w,v,u,t,s=this,r=null,q=s.a,p=q.length
if(p===0){q=s.b
p=s.c
x=p.a
if(q){w=new D.e(x.c.b.b).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben")
v=w
w=x
x=v}else{w=new D.e(x.c.b.b).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben")
v=w
w=x
x=v}x=B.d(x,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
w=w.c
u=B.d(q?new D.e(w.b.b).j("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck."):new D.e(w.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
if(q){q=A.otF(p)
q=E.jw(B.d(new D.e(w.b.b).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),r,!1,r,q)}else q=r
x=E.btL(q,u,x)
q=x}else{x=s.c
p=B.d(new D.e(x.a.c.b.b).oi(p),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
w=B.a([],y.p)
for(u=q.length,t=0;t<q.length;q.length===u||(0,B.H)(q),++t)w.push(A.otD(x,q[t]))
q=E.WK(w,p,r,r)}return q},
$S:307}
A.jeh.prototype={
$1(d){return this.a.a.c.mz(this.b.a)},
$S:22}
A.jei.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mz(v.a):x.dt(v)},
$S:0}
A.je5.prototype={
$2(d,e){var x=this.a.a.c.b.b,w=new D.e(x).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
x=x===H.ao?"\u060c ":" \xb7 "
return E.K4(G.dC4,e.e,null,w+x+this.b.gcL(0),null)},
$S:z+7}
A.jdR.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+1}
A.jdS.prototype={
$1(d){return d.y},
$S:z+1}
A.jdT.prototype={
$0(){var x=this.a,w=this.b
return A.c3y(x,w,new A.jdQ(x,w,this.c))},
$S:0}
A.jdQ.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c)},
$S:0}
A.jdU.prototype={
$0(){return A.dET(this.a,this.b)},
$S:0}
A.jdV.prototype={
$0(){var x=this.a,w=this.b
return A.c3y(x,w,new A.jdP(x,w))},
$S:0}
A.jdP.prototype={
$0(){var x=this.a,w=x.a.c.oG(this.b),v=x.gfi(),u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.b)
if(v==null)v=u
u=x.a.c.b.b
E.mZr(v,new D.e(u).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),new D.e(u).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),new A.jdO(x,w))},
$S:0}
A.jdO.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oQ(this.b)
x.z=w.giU()
x.W()
return null},
$S:0}
A.je7.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=H.bh[w]
t.push(new E.abi(new B.N(D.aW(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,u,new A.je6(d,v),!1,u,!1,u,u))}return E.WK(t,u,u,u)},
$S:z+15}
A.je6.prototype={
$0(){B.aB(this.a,!1).aQ(this.b.a)
return null},
$S:0}
A.je8.prototype={
$0(){return this.a.a.c.ov(this.b,this.c)},
$S:0}
A.jez.prototype={
$0(){return A.nKZ(this.a)},
$S:0}
A.jeg.prototype={
$1(d){return d.lm()},
$S:z+0}
A.jeA.prototype={
$0(){return A.jej(this.a)},
$S:10}
A.jey.prototype={
$1(d){return new AE.fg(new A.jeu(this.a,this.b),null)},
$S:z+16}
A.jeu.prototype={
$2(d,e){return B.h(B.a([new I.a5(new A.jes(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.j,12,C.c)},
$S:121}
A.jes.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null
if(B.a2(d,C.ab,y.w).w.a.a>=600){x=B.S(d,C.z)
x=x==null?j:x.gR()
w=e.b/(x==null?C.w:x).Z(1)>=350}else w=!1
v=e.b
if(w)v=(v-16)/2
x=this.b
u=new D.e(x.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
t=this.a
s=t.a
r=B.a([],y.j)
for(q=y.J,p=0;p<3;++p){o=L.iV[p]
n=new D.e(x.a.c.b.b)
r.push(new E.ql(o,new B.N([n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),q))}q=this.c
s=E.aXG(r,u,new A.jeo(t,q),s,y.b3)
u=new D.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.d)
for(m=y.u,p=0;p<3;++p){o=L.iZ[p]
l=new D.e(x.a.c.b.b)
n.push(new E.ql(o,new B.N([l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),m))}u=E.aXG(n,u,new A.jep(t,q),r,y.cL)
r=new D.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(H.bh[p].a)
l=x.a.c
k=y.N
m=E.n5Y(j,j,l.gkX(),r,new A.jeq(t,q),m,j,t.c,k)
l=new D.e(l.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(H.bT[p].a)
return F.bc(M.K,B.a([new B.u(v,j,s,j),new B.u(v,j,u,j),new B.u(v,j,m,j),new B.u(v,j,E.n5Y(j,j,x.a.c.gkU(),l,new A.jer(t,q),n,j,t.d,k),j)],y.p),M.av,C.y,M.K,16,16,j)},
$S:z+17}
A.jeo.prototype={
$1(d){return this.b.$1(new A.jen(this.a,d))},
$S:z+18}
A.jen.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.jep.prototype={
$1(d){return this.b.$1(new A.jem(this.a,d))},
$S:z+19}
A.jem.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.jeq.prototype={
$1(d){return this.b.$1(new A.jel(this.a,d))},
$S:17}
A.jel.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.jer.prototype={
$1(d){return this.b.$1(new A.jek(this.a,d))},
$S:17}
A.jek.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.jex.prototype={
$1(d){var x=null,w=this.b,v=w.a.c.b.b
return B.a([E.ey_(B.d(new D.e(v).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.jev(w,d)),E.HM(!1,B.d(new D.e(v).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,new A.jew(this.a,w,d))],y.p)},
$S:187}
A.jev.prototype={
$0(){A.nKZ(this.a)
this.b.$0()},
$S:0}
A.jew.prototype={
$0(){var x=this.b.a.c
new A.jet(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.jet.prototype={
$1(d){var x=this.a
d.a=x.a
d.d=x.c
d.e=x.d
d.b=x.b},
$S:z+0}
A.m2S.prototype={
$2(d,e){var x=null
return F.a3(new B.t(new B.D(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+20}
A.maV.prototype={
$1(d){return this.a.aQ(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.maW.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.man(d,u.e))
if(r==null)r=C.aC
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=u.c.$1(d)
w=B.a([],y.p)
v=J.cv(r)
if(v.gaf(r)>1)C.d.D(w,v.qd(r,v.gaf(r)-1))
w.push(E.jw(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,!1,t,new A.mao(d)))
if(v.gf6(r))w.push(v.gb5(r))
return F.a3(E.eyD(w,x,s),C.m,t,C.u,t,t,t,t,t,t,!1,C.x)},
$S:z+21}
A.man.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mao.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lA5.prototype={
$0(){return new I.a5(new A.lA4(this.a,this.b),null)},
$S:z+5}
A.lA4.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=e.b,p=q>=740,o=this.a,n=o.a.c,m=new D.e(n.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),l=this.b,k=B.a([],y.W)
for(x=y.i,w=0;w<2;++w){v=Ak.eL[w]
u=new D.e(o.a.c.b.b)
k.push(new E.qP(v,new B.N([u.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),u.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][v.a],r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),x))}t=E.n67(!p,n.gV4(),m,k,l,y.aG)
n=y.p
m=B.a([],n)
if(p)m.push(F.C(B.a([t,new B.u(300,r,A.nPp(o),r)],n),C.h,r,C.cU,C.j,0,r,r))
else C.d.D(m,B.a([t,A.nPp(o)],n))
switch(l.a){case 0:q=A.oAp(o)
o=A.oAo(o,p)
q=p?F.C(B.a([F.R(q,5),F.R(o,6)],n),C.v,r,C.b,C.j,20,r,r):B.h(B.a([q,o],n),C.k,r,C.b,C.j,16,C.c)
break
case 1:q=p?(q-20)/2:r
s=A.ovC(o)
if(q==null){q=B.a([new X.hI(A.nNe(o),150,12,r),A.nMT(o)],n)
if(s!=null)q.push(s)
q.push(A.nMA(o,220))}else{l=B.aL(A.nNe(o),y.l)
if(s!=null)l.push(s)
q=B.a([new X.hI(l,150,12,r),new X.hI(B.a([A.nMT(o),A.nMA(o,Math.max(220,q*7/12-52))],n),300,20,r)],n)}q=B.h(q,C.k,r,C.b,C.j,16,C.c)
break
default:q=r}m.push(q)
return B.h(m,C.k,r,C.b,C.j,16,C.c)},
$S:16}
A.lzH.prototype={
$3(d,e,f){var x=this.a
return F.e6(x.Te(d,e,new A.lzI(x,f)),C.eF)},
$S:1174}
A.lzI.prototype={
$0(){return this.a.a.c.jW(this.b)},
$S:0}
A.lzG.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aW(C.i.a2(d*60))},
$S:4}
A.lzF.prototype={
$1(d){var x=this.a.a.c
x.cx.a0(0,this.b,d)
x.W()
return null},
$S:116}
A.lzE.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:91}
A.lzN.prototype={
$0(){return A.lzJ(this.a)},
$S:10}
A.lzM.prototype={
$1(d){return new A.aTA(this.a.a.c,this.b)},
$S:z+23}
A.lzL.prototype={
$1(d){var x=null
return B.a([E.HM(!1,B.d(new D.e(this.a.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,new A.lzK(this.b,d))],y.p)},
$S:199}
A.lzK.prototype={
$0(){var x=this.a.gbc()
x=x==null?null:x.a.c.ot(x.gc_())
if(x===!0)this.b.$1(!0)},
$S:0}
A.lzX.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:u=v.a
t=u.c
t.toString
x=2
return B.ae(E.mZm(new A.lzW(u),t,y.y),$async$$0)
case 2:if(e===!0&&u.c!=null){u=u.a.c
u.f=!1
u.fd(H.bj)}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:10}
A.lzW.prototype={
$1(d){var x=null,w="Sign out",v="\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c",u="Abmelden",t=this.a.a.c.b.b,s=B.d(new D.e(t).j(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),r=B.d(new D.e(t).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.eyD(B.a([E.jw(B.d(new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lzO(d)),E.jw(B.d(new D.e(t).j(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lzP(d))],y.p),r,s)},
$S:z+6}
A.lzO.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lzP.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.lzY.prototype={
$1(d){var x=this.a
new A.lzV(x,d).$0()
x.W()
return null},
$S:z+4}
A.lzV.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lzZ.prototype={
$1(d){var x=this.a
new A.lzU(x,d).$0()
x.W()
return null},
$S:z+4}
A.lzU.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lA_.prototype={
$1(d){var x=this.a
new A.lzT(x,d).$0()
x.W()
return null},
$S:8}
A.lzT.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lA0.prototype={
$1(d){var x=this.a
new A.lzS(x,d).$0()
x.W()
return null},
$S:z+26}
A.lzS.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lA1.prototype={
$1(d){var x=this.a
new A.lzR(x,d).$0()
x.W()
return null},
$S:3}
A.lzR.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lA2.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).aW(C.i.a2(d*60))},
$S:z+27}
A.lA3.prototype={
$1(d){var x=this.a
new A.lzQ(x,d).$0()
x.W()
return null},
$S:8}
A.lzQ.prototype={
$0(){return this.a.e=C.i.a2(this.b*60)},
$S:0}
A.iNq.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gc_(),p=q.f?q.jl(r):C.dE,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.qK(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0)
n=E.npG($.dl(),p.v(0,"start"),m,u,o,l,q.gpB(),n)
l=p.v(0,"end")
l=E.n6_(new A.cj8(r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,new A.iNa(t),u),l,u,u)
o=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
m=B.a([],y.P)
for(x=y.E,w=0;w<3;++w){v=H.bh[w]
m.push(new E.ql(v.a,new B.N(D.aW(v.b,s),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),x))}s=E.aXG(m,o,new A.iNb(t),q,y.N)
q=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
o=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
return B.h(B.a([n,l,s,E.a2_(u,!1,u,!0,u,p.v(0,"note"),u,u,u,o,u,u,q,u,5,2,!1,new A.iNc(t),u,u,u,u,u)],y.p),C.k,u,C.b,C.j,12,C.c)},
$S:87}
A.iNa.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iMC(x,d).$0()
w.W()
return null},
$S:2}
A.iMC.prototype={
$0(){return this.a.gc_().c=this.b},
$S:0}
A.iNb.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iMB(x,d).$0()
w.W()
return null},
$S:1}
A.iMB.prototype={
$0(){return this.a.gc_().d=this.b},
$S:0}
A.iNc.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iMA(x,d).$0()
w.W()
return null},
$S:1}
A.iMA.prototype={
$0(){return this.a.gc_().e=this.b},
$S:0}
A.lN2.prototype={
$0(){return new I.a5(new A.lM3(this.a),null)},
$S:z+5}
A.lM3.prototype={
$2(a7,a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=null,a6=B.S(a7,C.z)
a6=a6==null?a5:a6.gR()
a6=(a6==null?C.w:a6).Z(1)
x=$.dl()
w=B.U(B.an(x),B.av(x),B.aF(x)+(1-B.b5(x)),0,0,0,0)
x=this.a
v=new I.co(A.oC0(x),x.w)
u=x.a.c
t=new I.co(new A.eok(new D.e(u.b.b),u.gj6().length,x.a.c.jb(w),x.a.c.hq(w),a5),x.y)
s=x.a.c.gnN()
u=B.d(new D.e(x.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute"),a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5)
r=y.p
q=B.a([],r)
if(s.length===0)q.push(E.HN(!1,a5,a5,a5,!1,a5,a5,a5,B.d(new D.e(x.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5),a5))
for(p=s.length,o=0;n=s.length,o<n;s.length===p||(0,B.H)(s),++o)q.push(A.oBn(x,s[o]))
p=x.a.c.b.b
m=B.d(new D.e(p).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5)
p=n===0?a5:new D.e(p).nY(new B.aU(s,new A.lLH(),B.aM(s).l("aU<1>")).gaf(0),s.length)
p=p==null?a5:B.d(p,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5)
q.push(E.HN(!1,Az.ah1,AA.TG,new A.lLI(x),!1,a5,G.etL,p,m,a5))
l=new I.co(E.WK(q,u,Ay.ik,a5),x.x)
u=x.a.c.b.b
q=new D.e(u).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
u=new D.e(u).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst.")
m=B.a([],y.f)
for(p=x.a.c.gnZ(),n=p.length,o=0;o<p.length;p.length===n||(0,B.H)(p),++o){k=p[o]
j=x.a.c
i=j.b.b
h=k.a
m.push(new E.K5(new B.N(D.aW(h[3],i),a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5),new B.N(j.c4(h[4]),a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5),new B.N(new D.e(x.a.c.b.b).nM(k),a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5)))}g=A.nPK(x,"blocks",q,u,m)
u=B.d(new D.e(x.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche"),a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5)
q=B.a([],r)
for(p=x.a.c.gmJ(),n=p.length,m=y.w,j=y.O,o=0;o<p.length;p.length===n||(0,B.H)(p),++o){f=p[o]
i=D.aW(f.b,x.a.c.b.b)
h=B.a2(a7,C.z,m)
h=h==null?a5:h.w
h=h==null?a5:h.gR()
h=(h==null?C.w:h).Z(1)
e=x.a
d=f.d
if(h>=1.6){h=e.c.c4(d)
e=x.a.c.b.b
d=e===H.ao?"\u060c ":" \xb7 "
e=h+d+new D.e(e).gcr()[B.b5(f.f)-1]
h=e}else h=e.c.c4(d)
e=B.a2(a7,C.z,m)
e=e==null?a5:e.w
e=e==null?a5:e.gR()
e=(e==null?C.w:e).Z(1)>=1.6?a5:new B.N(new D.e(x.a.c.b.b).gcr()[B.b5(f.f)-1],a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5)
q.push(new E.abi(new B.N(i,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5),new B.N(h,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5),new B.c4(AC.qa,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,new I.aw("today-later-lead-"+f.a,j)),e,new A.lLJ(x,f),!1,a5,!1,a5,a5))}if(x.a.c.gmJ().length===0)q.push(E.HN(!1,a5,a5,a5,!1,a5,a5,a5,B.d(new D.e(x.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5),a5))
a0=E.WK(q,u,a5,a5)
u=B.d(new D.e(x.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t"),a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5)
q=B.a([],r)
for(p=y.F,o=0;o<5;++o){a1=H.bT[o]
n=x.a.c
a2=D.aW(a1.b,n.b.b)
m=a1.a
f=n.jk(m)
m=Aj.i7(new E.WG(a2,32,a5,new I.aw("today-team-lead-"+m,j)),1.15,0)
n=x.c.q(p)
n=n==null?a5:n.w.c
if(n==null)n=$.c2()
i=x.a
if(f==null)i=new D.e(i.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
else{i=i.c.b.b
i=D.aW(f.b,i)}h=x.c.q(p)
h=h==null?a5:h.w.c
if(h==null)h=$.c2()
q.push(new B.n(G.cnz,new F.b8(C.y,C.b,C.j,C.h,a5,C.c,a5,8,B.a([new B.a6(!0,m,a5),new F.bn(1,C.a8,B.h(B.a([new B.N(a2,a5,n.b.f,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5),new B.N(i,a5,h.b.e,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5)],r),C.v,a5,C.b,C.j,2,C.c),a5)],r),a5),a5))}a3=E.WK(q,u,a5,a5)
u=x.a.c.jw(H.iQ)
a4=O.lm(new A.lLK(x),x.a.c.a.e.$0(),u,y.k)
u=new A.lMd()
q=x.a.c.b.b
p=$.dl()
n=new D.e(q).gcr()[B.b5(p)-1]
m=q===H.ao?"\u060c ":" \xb7 "
p=new D.e(q).hH(p)
q=x.c
q.toString
q=E.c5(q)
if(q==null)q=$.c2()
q=B.d(n+m+p,a5,a5,a5,a5,a5,a5,a5,a5,a5,q.b.r,a5,a5,a5,a5,a5)
p=new D.e(x.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
x=x.c
x.toString
x=E.c5(x)
x=B.a([B.h(B.a([q,B.J(a5,a5,a5,B.d(p,a5,a5,a5,a5,a5,a5,a5,a5,a5,(x==null?$.c2():x).b.b,a5,a5,a5,a5,a5),!1,a5,a5,a5,a5,a5,!1,a5,!1,a5,a5,!0,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,C.o,a5)],r),C.v,a5,C.b,C.j,4,C.c)],r)
a6=a8.b/a6>=610
if(a6)x.push(E.FH(R.lT(a5,B.a([new R.fu(a5,a5,B.a([new A5.aOB(S.m5,v,a5),A1.iF,t],r))],y.S),G.e1D,S.dC,S.a0n),!1,L.iL,a5,a5,a5))
else C.d.D(x,B.a([E.FH(v,!1,L.iL,a5,a5,a5),E.FH(t,!1,a5,a5,a5,a5)],r))
if(a6)x.push(F.C(B.a([F.R(u.$1(B.a([l,g,a0],r)),6),F.R(u.$1(B.a([a3,a4],r)),5)],r),C.v,a5,C.b,C.j,20,a5,a5))
else C.d.D(x,B.a([l,g,a3,a4,a0],r))
return u.$1(x)},
$S:9}
A.lLH.prototype={
$1(d){return d.y},
$S:z+1}
A.lLI.prototype={
$0(){return this.a.bv(H.d7)},
$S:0}
A.lLJ.prototype={
$0(){return this.a.dt(this.b)},
$S:0}
A.lLK.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=this.a,n=o.a.c.b.b,m=new D.e(n).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten")
n=new D.e(n).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t.")
x=B.a([],y.f)
for(w=J.O(o.a.c.z.a[0]),v=e.b;w.B();){u=w.gF()
t=o.a.c
s=t.b.b
r=u.a
t=new D.e(s).l3(u,t.cW(r[3]))
s=o.a.c.b.b
q=D.aW(r[4],s)
r=r[0]
v.toString
x.push(new E.K5(new B.N(t,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),new B.N(q,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),new B.N(new D.e(s).oR(r,v),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)))}return A.nPK(o,"feed",m,n,x)},
$S:75}
A.lMd.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,16,C.c)},
$S:60}
A.lHa.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+1}
A.lHc.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t,s,r,q,p,o
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:p=v.a
o=p.c
o.toString
u=p.a
if(v.b){t=u.c
s=new D.e(t.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln")
r=s
s=t
t=r}else{t=u.c
s=new D.e(t.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
r=s
s=t
t=r}u.toString
x=2
return B.ae(A.m9Y(null,new A.lHe(p,v.c),new D.e(s.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),o,t,y.N),$async$$0)
case 2:q=e
if(p.c!=null&&q!=null){p=p.a.c
o=p.a
o.o_(q)
p.z=o.giU()
p.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:10}
A.lHe.prototype={
$1(d){var x,w,v,u,t,s,r=null,q=this.a,p=q.a.c.b.b,o=new D.e(p).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
p=new D.e(p).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben")
x=B.a([],y.c)
for(w=this.b,v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s=q.a.c
x.push(new P.bV(D.aW(t.b,s.b.b),r,r,new A.lHd(d,t),s.c4(t.d),C.ap,r,!0,r))}return new A.aXu(x,o,p,r)},
$S:z+28}
A.lHd.prototype={
$0(){B.aB(this.a,!1).aQ(this.b.a)
return null},
$S:0}
A.lHf.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.dW(s.a)
x=new D.e(t).oa(s)
u=new D.e(u.a.c.b.b).oJ(x)
return V.cJ(C.F,B.J(v,v,v,B.d(x,L.jh,v,v,v,v,v,v,v,v,w.c.a.v6(w.d.k2,Aa.a5,44,1.05),v,C.U,v,v,v),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),W.aB)},
$S:94}
A.lHb.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:75}
A.lEd.prototype={
$0(){var x=this.b
return this.a.a.c.iO(B.a([x.a],y.s),!x.y)},
$S:0}
A.lEc.prototype={
$3(d,e,f){var x,w,v,u=this,t=null,s=u.a,r=s.y,q=r||e.k(0,C.B),p=e.k(0,C.t),o=u.b,n=u.c,m=n.c
if(q){m.toString
m=E.c5(m)
x=E.FI(o,!1,(m==null?$.c2():m).at.a.b)}else{m.toString
m=E.c5(m)
x=E.qm(o,!1,(m==null?$.c2():m).at.a.b)}m=x.rY(p?o.fx:t)
if(r)o=B.b6(A_.cW,t,t,o.Q,t,t,t,t,t,t,t,16,t,t)
else o=new E.pD(p||e.k(0,C.T),7,t,t)
o=B.b9(B.Q(o,t,t),24,t)
w=D.aW(s.b,n.a.c.b.b)
v=n.c
v.toString
v=E.c5(v)
if(v==null)v=$.c2()
r=r?C.ki:C.aL
r=B.d(w,t,t,t,t,t,t,t,t,t,v.b.d.cus(r,C.a9),t,t,t,t,t)
v=n.a.c.c4(s.d)
n=n.c
n.toString
n=E.c5(n)
w=y.p
w=B.a([new E.jn(m,o,new I.aw("today-plan-lead-"+s.a,y.O)),F.R(B.h(B.a([r,B.d(v,t,t,t,t,t,t,t,t,t,(n==null?$.c2():n).b.e,t,t,t,t,t)],w),C.v,t,C.b,C.j,2,C.c),1)],w)
if(u.d)w.push(new E.pD(!0,9,t,At.kQ))
return new B.n(As.uT,F.C(w,C.h,t,C.b,C.j,12,t,t),t)},
$S:346}
A.lFh.prototype={
$2(d,e){var x,w,v,u,t,s=this,r=B.S(d,C.z)
r=r==null?null:r.gR()
r=(r==null?C.w:r).Z(230)
x=s.c
w=new A.lFi(s.a,s.b,d,d.q(y.I).w===C.D,e.b<r,x,s.d)
r=B.a([],y.p)
for(x=I.a_(x,0,y.L),v=J.O(x.a),x=x.b,u=new I.a0(v,x);u.B();){t=u.c
t=t>=0?new B.v(x+t,v.gF()):B.M(B.Z())
r.push(w.$2(t.a,t.b))}return B.h(r,C.k,null,C.b,C.j,0,C.c)},
$S:9}
A.lFi.prototype={
$2(d,e){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=e.a,n=F.bo(o,q,q,q,q,p.d,q,q,q),m=r.b,l=m==="blocks"?C.U:r.c.q(y.I).w,k=e.c
l=B.jJ(k,l)
p=p.e
x=r.e
w=F.bo(l,q,q,q,!1,p,r.d!==x?C.na:C.mw,q,q)
l=e.b
v=y.aX
v=B.v3(new B.iP(B.a([k,o,l],y.bU),v),new A.lFj(),v.l("b7.E"),y.aD).aC(0,", ")
o=y.p
k=B.a([],o)
u=r.f
if(d<u.length-1){t=r.r.c
t.toString
t=E.c5(t)
k.push(new B.dk(11,11,q,0,2,q,new B.aA((t==null?$.c2():t).a.ay,!0,q,q),q))}u=d===u.length-1?0:24
t=r.r
s=t.c
s.toString
s=E.c5(s)
if(s==null)s=$.c2()
t=t.c
t.toString
t=E.c5(t)
m=B.Q(B.b1(C.J,G.b8h,C.C,q,q,new B.ah(s.a.d,q,A2.e3((t==null?$.c2():t).a.ay,-1,C.O,1.5),q,q,q,q,C.bD),q,22,new I.aw("today-"+m+"-lead-"+d,y.O),q,q,q,q,22),q,q)
t=B.a([],o)
if(x)C.d.D(t,B.a([n,w],o))
else t.push(F.C(B.a([F.R(n,1),w],o),C.di,q,C.b,C.j,8,C.aN,q))
l.toString
t.push(F.bo(l,q,q,q,q,p,q,q,q))
k.push(new B.n(new B.K(0,0,0,u),F.C(B.a([new B.u(24,q,m,q),F.R(B.h(t,C.v,q,C.b,C.j,0,C.c),1)],o),C.v,q,C.b,C.j,12,q,q),q))
return B.J(q,q,q,new B.ac(C.N,q,C.a0,C.m,k,q),!0,q,q,q,q,q,!0,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,v,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q)},
$S:z+29}
A.lFj.prototype={
$1(d){return d.c},
$S:1198}
A.lUc.prototype={
$2(d,e){return new B.bv(new A.lUa(this.a,e),null,$.hz.h0$,null)},
$S:309}
A.lUa.prototype={
$2(d,e){return this.a.chZ(d,this.b)},
$S:11}
A.lU5.prototype={
$1(d){return A.evi(this.a,d,this.b,this.c).b},
$S:31}
A.lU6.prototype={
$2(d,e){return d>e?d:e},
$S:15}
A.lU7.prototype={
$1(d){return Math.ceil(A.evi(this.a,d,this.b,1/0).a)},
$S:31}
A.lU8.prototype={
$2(d,e){return d>e?d:e},
$S:15}
A.lU9.prototype={
$3(d,e,f){var x=this,w=null,v=x.a.a,u=x.b
return new E.kh(E.qQ(v,v.k1,10),new B.n(new B.K(u,10,u,10),B.h(B.a([new B.a6(!0,new B.u(w,x.c,B.d(e,w,w,w,w,w,w,w,w,w,x.d,w,w,w,w,w),w),w),V.cJ(C.F,new B.u(x.e,w,B.d(f,w,w,w,w,w,w,e+", "+f,w,w,x.f,w,w,w,w,w),w),W.aB)],y.p),C.v,w,C.b,C.j,5,C.c),w),new I.aw("today-stat-"+d,y.O))},
$S:556}
A.iw2.prototype={
$2(d,e){var x=e.d
x=!(x<1/0)||x>=100?4:2
return this.a.chX(d,x)},
$S:9}
A.ivU.prototype={
$1(d){var x=$.dl()
return B.an(d)===B.an(x)&&B.av(d)===B.av(x)&&B.aF(d)===B.aF(x)},
$S:145}
A.ivV.prototype={
$1(d){return A.evi(this.a,d,this.b,1/0).a},
$S:31}
A.ivW.prototype={
$2(d,e){return d>e?d:e},
$S:15}
A.ivX.prototype={
$2(d,e){return d>e?d:e},
$S:41}
A.iw1.prototype={
$1(d){return this.a.c.aW(C.i.a2(d*60))},
$S:4}
A.ivY.prototype={
$1(d){return A.evi(this.a,this.b.$1(d.a),this.c,1/0).a},
$S:z+30}
A.ivZ.prototype={
$2(d,e){return d>e?d:e},
$S:15}
A.iw0.prototype={
$1(d){var x=this.b[C.i.a2(d)]
return this.a.c.gcr()[B.b5(x)-1]},
$S:4}
A.iw_.prototype={
$2(d3,d4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6=this,c7=null,c8=d4.b,c9=y.c0.a(d4.e),d0=Math.abs(c9.gka()),d1=d4.y,d2=d1==null?c7:d1.b
d1=d3.q(y.I).w
x=d4.as.k(0,C.t)
w=d2!=null
v=w&&c9.dP(0,d2)>c8.gb4().a!==(d1===C.D)
d1=c6.b
u=d1.k1
t=E.qQ(d1,u,10)
s=c6.c===0
r=y.o
if(s){r=B.a([],r)
for(q=d4.w,p=q.length,o=c8.d,n=0;n<q.length;q.length===p||(0,B.H)(q),++n){m=q[n]
if(m.a===0)r.push(new B.v(m,o))}l=r}else{r=B.a([],r)
for(q=d4.w,p=q.length,n=0;n<q.length;q.length===p||(0,B.H)(q),++n){m=q[n]
r.push(new B.v(m,m.b))}l=A.oNR(r,c6.d*1.6,y.ck)}r=x?t.rY(d1.fx):t
q=y.p
p=B.a([],q)
if(s){s=c8.a
o=c8.b
p.push(B.dG(c7,B.Q(B.d(c6.a.c.j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),c7,c7,c7,c7,c7,c7,c7,c7,c7,c6.e,C.a1,c7,c7,c7,c7),c7,c7),c8.d-o,c7,s,c7,o,c8.c-s))}for(s=l.length,o=c8.a,k=c8.c-o,j=c6.f,i=12+c6.r,h=i-10,g=c6.d/2,f=c6.e,n=0;n<l.length;l.length===s||(0,B.H)(l),++n){e=l[n]
d=e.b
C.d.D(p,B.a([new B.lQ(o,d-0.5,c7,c7,k,1,new B.aA(j.C(0.14),!0,c7,c7),c7),new B.dk(4,d-g,c7,c7,h,c7,new V.iG(W.aB,C.aK,new B.N(e.a.c,c7,f,c7,c7,c7,c7,!1,c7,c7,c7,c7,c7,c7,c7,c7,c7),c7),c7)],q))}for(s=I.a_(C.d.gcL(d4.x).b,0,y.cJ),o=J.O(s.a),s=s.b,k=new I.a0(o,s),h=y.O,g=c6.a,e=g.c,a0=c6.Q,a1=c6.y+8<=d0,a2=d0/2,a3=c8.d,a4=d4.f,a5=c8.b,a6=a3-a5,g=g.d,a7=d0*0.34,a8=d0*0.68,a9=d4.a.b-a3,b0=c6.w,b1=c6.x,b2=c6.z,b3=e.a===H.ao;k.B();){b4=k.c
b4=b4>=0?new B.v(s+b4,o.gF()):B.M(B.Z())
b5=b4.a
b6=b4.b
b4=b6.a
b7=c9.dP(0,b4)
b8=j.C(u.cT()>0.4?0.09:0.1)
b9=new B.aj(2,2)
c0=c9.dP(0,b4)
if(g[b5]===0)c1=2
else{c1=b6.b
c1.toString
c1=C.i.G(a3-a4.dP(0,c1),1,a6)}c2=""+b5
c3=d2===b5||b5===b0?b1:j
c4=new B.aj(2,2)
b4=c9.dP(0,b4)
if(a1)c5=b2[b5]
else{c5=a0[b5]
c5=(b3?H.cd[B.b5(c5)-1]:e.gcr()[B.b5(c5)-1])[0]}C.d.D(p,B.a([new B.lQ(b7-a7,a5,c7,c7,a8,a6,new B.ad(new B.ah(b8,c7,c7,new B.dK(b9,b9,b9,b9),c7,c7,c7,C.V),C.S,c7,c7),c7),new B.lQ(c0-a7,c7,c7,a9,a8,c1,new B.ad(new B.ah(c3,c7,c7,new B.dK(c4,c4,c4,c4),c7,c7,c7,C.V),C.S,c7,new I.aw("today-day-slot-"+c2,h)),c7),new B.lQ(b4-a2,c7,c7,6,d0,c7,new B.d5(C.J,c7,c7,new B.N(c5,c7,f,c7,c7,c7,c7,c7,c7,c7,1,c7,c7,c7,c7,c7,new I.aw("today-day-label-"+c2,h)),c7),c7)],q))}if(w){c9=v?i:c7
w=v?c7:12
d1=A2.e3(d1.ay,-1,C.O,1)
s=B.b3(3)
a0=a0[d2]
a0=e.gcr()[B.b5(a0)-1]
q=b3?"\u060c ":" \xb7 "
p.push(new B.dk(c9,5,w,c7,c7,c7,new B.ad(new B.ah(u,c7,d1,s,c7,c7,c7,C.V),C.S,new B.n(Av.Kv,B.d(a0+q+e.aW(g[d2]),c7,c7,c7,c7,c7,c7,c7,c7,c7,c6.as.b.e.u(j),c7,c7,c7,c7,c7),c7),c7),c7))}return new E.kh(r,new B.ac(C.N,c7,C.a0,C.m,p,c7),L.iM)},
$S:z+31}
A.lZO.prototype={
$1(d){return new E.a22(d,null)},
$S:z+33}
A.lZw.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.eyD(B.a([E.ey_(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lZe(d)),E.jw(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lZf(d)),E.HM(!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,new A.lZg(d))],y.p),u,v)},
$S:z+6}
A.lZe.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lZf.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lZg.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.m_u.prototype={
$0(){return this.a.bv(this.b)},
$S:0}
A.lY7.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=null,p=this.a,o=p.a.c
if(!o.f){o=o.b.b
x=B.d(new D.e(o).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
return A.aXE(E.btL(E.HM(!1,B.d(new D.e(o).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),q,q,new A.lXT(p)),q,x),q,!0,q)}switch(o.r.a){case 0:o=A.oCK(p)
break
case 1:o=A.otH(p)
break
case 2:o=A.oAr(p)
break
case 3:o=A.oAq(p)
break
default:o=q}x=B.a([],y.cV)
for(w=I.a_(B.a([new B.v(p.w,K.aG),new B.v(p.x,K.bp),new B.v(p.y,K.bp),new B.v(p.z,K.aG)],y.U),0,y.b),v=J.O(w.a),w=w.b,u=new I.a0(v,w);u.B();){t=u.c
t=t>=0?new B.v(w+t,v.gF()):B.M(B.Z())
s=t.a
r=t.b
t=p.a.c.b.b
x.push(new E.a23(r.a,new D.e(t).gkh()[s].a,new D.e(t).gkh()[s].b,r.b))}w=p.a.c
v=w.CW
return E.npZ(p.ci_(o),w.gpE(),v,x)},
$S:138}
A.lXT.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fd(H.bj)
return null},
$S:0}
A.lWF.prototype={
$1(d){return this.a.bv(H.bJ[d])},
$S:2}
A.lWD.prototype={
$3(d,e,f){var x,w,v,u,t,s=null,r=f.b,q=r===K.bM,p=f.a,o=p.k(0,C.Y),n=o||p.k(0,C.B),m=this.a,l=m.c
l.toString
l=E.c5(l)
x=(l==null?$.c2():l).a
l=n?E.FI(x,!1,10):E.qm(x,!1,10)
w=l.rY(p.k(0,C.t)?x.fx:s)
l=x.Q
v=B.mY(e.b,new B.ba(17,s,s,s,s,l,s,s,s),s)
u=new E.pD(o,6,s,s)
p=q?C.W:C.a1
m=m.c
if(q){m.toString
m=E.c5(m)
m=(m==null?$.c2():m).b.d}else{m.toString
m=E.c5(m)
m=(m==null?$.c2():m).b.e}t=B.d(e.a,s,s,s,s,s,s,s,s,s,m.u(l),p,s,s,s,s)
p=q?10:7
m=q?12:3
l=y.p
if(q)r=F.C(B.a([u,v,F.R(t,1)],l),C.h,s,C.b,C.j,9,s,s)
else{l=B.a([F.C(B.a([v,u],l),C.h,s,C.bL,C.j,5,s,s)],l)
if(r===K.bl)l.push(t)
r=B.h(l,C.h,s,C.b,C.f,3,C.c)}return new B.n(B0.dj,new E.kh(w,new B.n(new B.K(m,p,m,p),r,s),s),s)},
$S:z+34}
A.lWE.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=null,p="Fieldwork Studio",o=e.a
if(o===K.bl){o=B.S(d,C.z)
x=o==null?q:o.gR()
if(x==null)x=C.w
w=new A.lWG(this.a,x,d)
o=B.a([],y.p)
for(v=e.b,u=0;u<4;++u){t=H.bJ[u]
o.push(new F.bn(w.$1(t),C.a8,v[t.a],q))}return new E.E1(q,q,I.eq(!0,new B.n(B1.z0,F.C(o,C.h,q,C.b,C.j,0,q,q),q),!0,!1,C.H,!0,!1),q)}s=o===K.bM
o=s?240:72
if(s){v=this.a
r=v.c
r.toString
r=E.c5(r)
r=(r==null?$.c2():r).d.d
if(r==null)r=0.7
v=v.c
v.toString
v=E.c5(v)
v=F.C(B.a([Z.aig,new F.au(1,C.R,new AM.bD(r,B.d("Stint",q,q,q,q,q,q,q,q,q,(v==null?$.c2():v).b.c.ck(C.ag),q,q,q,q,q),q),q)],y.p),C.h,q,C.b,C.j,9,q,q)}else v=B4.a9L
v=B.a([new B.u(q,56,new B.n(B3.jo,v,q),q)],y.p)
if(s)v.push(new E.a1Z(B.d(new D.e(this.a.a.c.b.b).j(p,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",p),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),q,q,q))
C.d.D(v,e.b)
return new B.u(o,q,new E.E1(q,q,I.eq(!0,new B.n(B2.a7f,B.h(v,C.k,q,C.b,C.j,0,C.c),q),!0,!1,C.H,!0,!0),q),q)},
$S:z+35}
A.lWG.prototype={
$1(d){var x,w,v=null,u=this.b
if(u.Z(1)<=1.4)return 1
x=this.a
w=new D.e(x.a.c.b.b).NW(d)
x=x.c
x.toString
x=E.c5(x)
return C.i.ca(AW.ks(v,B.bd(v,v,v,v,v,v,v,v,v,(x==null?$.c2():x).b.e,w),this.c.q(y.I).w,u)+14)},
$S:z+36}
A.hHP.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfw().b,u=new A.hHR(w),t=new A.hI0(v),s=t.$1(C.af),r=t.$1(C.I),q=x
switch(v.a.a){case 0:break
case 1:q=C.af
break
case 2:q=C.I
break}return E.npA(q,new A.hHu(w,v),r,!1,x,new B.lN(v.b.b,x,x),x,new A.hHv(u),new A.hHw(u),L.i8,s,"Stint")},
$S:z+37}
A.hHR.prototype={
$0(){var x=this.a
return new A.cln(x.gfw(),x.e)},
$S:42}
A.hI0.prototype={
$1(d){var x=this.a,w=E.o3P(x.r,x.f,d)
if(x.c)return w.lD(B6.hY)
return w},
$S:z+38}
A.hHv.prototype={
$1(d){return B.a([A.nji(new A.hHb(this.a))],y.ci)},
$S:150}
A.hHb.prototype={
$1(d){return this.a.$0()},
$S:7}
A.hHw.prototype={
$1(d){return A.nji(new A.hHa(this.a))},
$S:103}
A.hHa.prototype={
$1(d){return this.a.$0()},
$S:7}
A.hHu.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=null,p=this.b,o=B.a2(d,q,y.w).w,n=p.d
if(n==null){n=B.S(d,C.z)
n=n==null?q:n.gR()
if(n==null)n=C.w}else n=new B.c0(n)
n=o.oE(!0,n)
o=y.C
x=y.aI
w=B.az(o,x)
for(v=[!1,!0],u=this.a,t=0;t<2;++t){s=v[t]
r=!s
w.D(0,B.bT([new B.cG(C.f8,r,!1,!1,s,C.aO),new A.hHc(u),new B.cG(C.cT,r,!1,!1,s,C.aO),new A.hHd(u)],o,x))}return new O.ho(p,B.hy(new Ap.hw(w,e,q),n),q)},
$S:z+25}
A.hHc.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.i5()},
$S:0}
A.hHd.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.UO()},
$S:0}
A.mbe.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:128};(function aliases(){var x=A.cpC.prototype
x.bxs=x.m})();(function installTearOffs(){var x=a._instance_0u
x(A.c_5.prototype,"giv","cd",3)
var w
x(w=A.brc.prototype,"gUN","UO",2)
x(w,"gip","eb",3)
x(w,"gkT","i5",2)})();(function inheritance(){var x=a.mixinHard,w=a.inheritMany,v=a.inherit
w(B.i,[A.aXu,A.cj8,A.dtr,A.eok,A.dqL])
w(B.d6,[A.eyh,A.eyd,A.eyg,A.iEq,A.iEr,A.iH6,A.iH7,A.iH8,A.iH9,A.iHa,A.iHb,A.iHc,A.iHd,A.iHf,A.iHg,A.lz1,A.keG,A.keY,A.jeE,A.jeD,A.jeC,A.jee,A.jed,A.jeb,A.jec,A.je_,A.jdZ,A.jdY,A.jdX,A.jdW,A.jeh,A.jdR,A.jdS,A.je7,A.jeg,A.jey,A.jeo,A.jep,A.jeq,A.jer,A.jex,A.jet,A.maV,A.maW,A.man,A.lzH,A.lzG,A.lzF,A.lzE,A.lzM,A.lzL,A.lzW,A.lzY,A.lzZ,A.lA_,A.lA0,A.lA1,A.lA3,A.iNa,A.iNb,A.iNc,A.lLH,A.lMd,A.lHa,A.lHe,A.lHf,A.lEc,A.lFj,A.lU5,A.lU7,A.lU9,A.ivU,A.ivV,A.iw1,A.ivY,A.iw0,A.lZO,A.lZw,A.lWF,A.lWD,A.lWG,A.hI0,A.hHv,A.hHb,A.hHw,A.hHa,A.mbe])
w(B.dV,[A.eye,A.eyc,A.eyf,A.iDR,A.iDS,A.iJn,A.iJ0,A.iHh,A.jeB,A.jef,A.jea,A.je9,A.je5,A.jeu,A.jes,A.m2S,A.lA4,A.lA2,A.iNq,A.lM3,A.lLK,A.lHb,A.lFh,A.lFi,A.lUc,A.lUa,A.lU6,A.lU8,A.iw2,A.ivW,A.ivX,A.ivZ,A.iw_,A.lY7,A.lWE,A.hHP,A.hHu])
w(B.k,[A.cid,A.aTA,A.cjb,A.bQq,A.cln])
w(B.m,[A.c_5,A.c_y,A.cpC,A.brc,A.d8d])
w(B.dR,[A.je0,A.je1,A.je2,A.je3,A.je4,A.jei,A.jdT,A.jdQ,A.jdU,A.jdV,A.jdP,A.jdO,A.je6,A.je8,A.jez,A.jeA,A.jen,A.jem,A.jel,A.jek,A.jev,A.jew,A.mao,A.lA5,A.lzI,A.lzN,A.lzK,A.lzX,A.lzO,A.lzP,A.lzV,A.lzU,A.lzT,A.lzS,A.lzR,A.lzQ,A.iMC,A.iMB,A.iMA,A.lN2,A.lLI,A.lLJ,A.lHc,A.lHd,A.lEd,A.lZe,A.lZf,A.lZg,A.m_u,A.lXT,A.hHR,A.hHc,A.hHd])
v(A.ekj,A.cpC)
x(A.cpC,B.dr)})()
B.cy(b.typeUniverse,JSON.parse('{"aXu":{"i":[],"b":[]},"cid":{"k":[],"b":[]},"aTA":{"k":[],"b":[]},"c_y":{"m":["aTA"]},"cjb":{"k":[],"b":[]},"brc":{"m":["cln"]},"bQq":{"k":[],"b":[]},"cln":{"k":[],"b":[]},"c_5":{"m":["cid"]},"cj8":{"i":[],"b":[]},"dtr":{"i":[],"b":[]},"ekj":{"m":["cjb"]},"eok":{"i":[],"b":[]},"dqL":{"i":[],"b":[]},"d8d":{"m":["bQq"]}}'))
var y=(function rtii(){var x=B.L
return{h:x("eS"),q:x("qP<eS>"),M:x("qP<en>"),R:x("qP<uB>"),i:x("qP<xb>"),V:x("qP<A>"),Y:x("ql<eS>"),x:x("ql<ef>"),E:x("ql<l>"),u:x("ql<ek>"),J:x("ql<el>"),G:x("ql<r>"),L:x("K5"),k:x("aX"),D:x("jg"),I:x("e2"),m:x("cj<x,pi>"),Q:x("o<MU>"),A:x("o<qP<eS>>"),_:x("o<qP<en>>"),B:x("o<qP<uB>>"),W:x("o<qP<xb>>"),a:x("o<qP<A>>"),K:x("o<ql<eS>>"),r:x("o<ql<ef>>"),P:x("o<ql<l>>"),d:x("o<ql<ek>>"),j:x("o<ql<el>>"),ae:x("o<ql<r>>"),X:x("o<QG>"),f:x("o<K5>"),cV:x("o<a23>"),bT:x("o<f>"),g:x("o<aX>"),e:x("o<cF>"),aa:x("o<dd>"),c:x("o<bV>"),aJ:x("o<cV>"),T:x("o<dU>"),U:x("o<+(dM<m<k>>,jv)>"),o:x("o<+(eW,r)>"),a8:x("o<+glyph,name,run(j,l,~())>"),ci:x("o<d4<@>>"),s:x("o<l>"),S:x("o<fu>"),p:x("o<b>"),n:x("o<r>"),bU:x("o<b?>"),bs:x("al<fk>"),z:x("al<m<k>>"),dc:x("al<c_y>"),t:x("al<brc>"),cd:x("b2<aX,l>"),Z:x("b2<l,r>"),w:x("eT"),aw:x("en"),c0:x("EQ"),cJ:x("cF"),ck:x("eW"),b:x("+(dM<m<k>>,jv)"),aL:x("+glyph,name,run(j,l,~())"),C:x("h_"),aV:x("ef"),N:x("l"),cL:x("ek"),b3:x("el"),aC:x("uB"),aG:x("xb"),v:x("lE<l>"),O:x("aw<l>"),aX:x("iP<N>"),l:x("b"),F:x("aU6"),y:x("A"),cb:x("r"),bL:x("x"),cM:x("a8?"),aD:x("l?"),H:x("~"),aI:x("~()")}})();(function constants(){var x=a.makeConstList
G.b8h=new E.pD(!1,10,null,null)
G.b8J=new E.abq(null,24,null)
G.cnz=new B.K(12,11,12,11)
G.dC4=new B.c4(Ab.k2,17,null,null,null,null,null,null,null,null,null,null,null,null)
G.dCi=new B.c4(A7.FS,16,null,null,null,null,null,null,null,null,null,null,null,null)
G.dDa=new B.c4(Ar.pj,14,null,null,null,null,null,null,null,null,null,null,null,null)
G.dOB=x([AY.a9H,AZ.v2,B_.r7,A7.FS],B.L("o<j>"))
G.cwf=new R.RW(6)
G.cwe=new R.RW(5)
G.e1D=new B.cj([0,G.cwf,1,AD.azH,2,G.cwe],y.m)
G.cwc=new Aw.wD(10)
G.e3J=new B.cj([1,G.cwc],y.m)
G.fin=new B.aH(AB.th,B.L("aH<h3?>"))
G.eTK=new B.E(48,64)
G.fi3=new B.aH(G.eTK,B.L("aH<E?>"))
G.etL=new A8.be(null,null,null,null,null,null,null,null,null,G.fin,G.fi3,null,null,null,null,null,null,null,null,null,null,null,null,A9.aS)
G.eu9=new A8.be(null,null,null,null,null,null,null,null,null,AT.b4j,null,null,null,null,null,null,null,null,null,null,null,null,null,A9.aS)
G.fbY=new AN.aPQ(68,48,null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pdi","o9e",()=>{var w,v,u,t,s=B.a([],B.L("o<oM>"))
for(w=$.npb(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.w9(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["OfOcrOF9dQiFa1L684u0G2zzLDM="]=a.current})($__dart_deferred_initializers__);