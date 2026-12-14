((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Ae,G,Y,Af,Ag,Ah,Z,Ai,S,Aj,Ak,O,Al,L,D,Am,A3,An,Ao,A4,Ap,F,Aq,A_,Q,A5,Ar,U,As,At,Au,A6,Av,P,A7,A8,Aw,Ax,Ay,Az,A0,AA,A9,AB,AC,Aa,Ab,AD,AE,H,K,AF,M,AG,AH,AI,AJ,AK,A={
eiv(d,e,f){return new A.chw(d,f,e,null)},
chw:function chw(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
eiw:function eiw(d){this.a=d},
cin:function cin(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.r=f
_.w=g
_.x=h
_.y=i
_.a=j},
mWw(d){var x,w,v,u,t,s=null,r=Q.x5(d.a.c).a,q=r[3],p=r[1],o=r[0],n=r[2]
r=d.a.c.b.b
x=new D.e(r).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(r).b4(q)
w=new D.e(d.a.c.b.b).mu(q)
v=p===0
u=v?s:new D.e(d.a.c.b.b).b4(Math.abs(p))
A:{if(0===p){t=s
break A}if(p>0){t=M.e8
break A}t=M.f2
break A}r=A.mhY(u,v?s:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),s,x,t,r,w)
x=d.a.c.b.b
w=new D.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new D.e(x).b4(o)
u=new D.e(d.a.c.b.b).mu(o)
return B.a([r,A.mhY(s,s,new D.e(d.a.c.b.b).ql(n),w,s,x,u)],y.cR)},
nDg(d){var x,w,v,u=null,t=d.a.c.glI().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pF(x.gpX(),t)
x=A.mhY(u,u,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x,u)
break A}return x},
mWc(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=Q.x3(d.a.c),s=d.a.c,r=s.b.b,q=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new D.e(r).gkP()
s=Q.x4(s)
return B.i(B.a([E.cir(B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),new E.bmu(t.c,t.a,t.b,p,0,60,r,s,x)],y.p),C.k,x,C.b,C.j,12,C.c)},
mVU(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new D.e(d.a.c.b.b).j(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glI().length,n=d.a,m=d.c
if(o===0){o=new D.e(n.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
m.toString
m=E.ca(m)
p.push(B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.c5():m).b.f,w,w,w,w,w))}else{o=new D.e(n.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
m.toString
m=E.ca(m)
o=B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.c5():m).b.f,w,w,w,w,w)
n=d.a.c
m=new D.e(n.b.b).j(v,u,t,s)
n=Q.x1(n)
x=d.a.c
C.d.D(p,B.a([o,new E.bmD(n,m,new A.jF6(d),new D.e(x.b.b).gkP(),Q.x2(x),e,w)],q))}p=B.i(p,C.k,w,C.b,C.j,12,C.c)
return B.i(B.a([E.cir(B.d(r,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)),p],q),C.k,w,C.b,C.j,12,C.c)},
nGi(d){var x=null
return AG.ww(B.J(x,x,x,B.uf(C.n,x,d.e,C.e4,B.vh(),new A.kER(d),x,x,C.jm,!1,x,C.jA),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.kES(d),y.H)},
mY3(a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g=a0.a.c.gjD(),f=a0.a.c,e=f.c,d=J.hh(f.z.a[3])&&e.go6()
f=a0.a.c
x=a0.avV(new D.e(f.b.b).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),!0)
w=a0.a.c.b.b
v=new D.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID")
u=new D.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
u=E.mB_(new D.e(w).j("Clear","\u0645\u0633\u062d","\u30af\u30ea\u30a2","Leeren"),a0.f,v,h,new A.kCD(a0),u)
v=A.nFO(a0)
w=e.gj8()
t=a0.a
if(w===0)w=new D.e(t.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{w=t.c.b.b
w=new D.e(w).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(w).dI(e.gj8())+")"}v=E.ka(B.d(w,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,!1,h,v)
w=a0.a.c
t=w.e
w=w.b.b
s=y.p
w=B.a([u,H.bg(K.L,B.a([v,E.ka(B.d(t?new D.e(w).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(w).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,!1,h,new A.kCE(a0))],s),K.au,C.x,K.L,8,12,h)],s)
v=a0.a.c
if(v.e){u=y.N
v=new D.e(v.b.b).oS(S.fR(v.d,u).a.a)
t=a0.c
t.toString
t=E.ca(t)
v=B.J(h,h,h,B.d(v,h,h,h,h,h,h,h,h,h,(t==null?$.c5():t).b.e,h,h,h,h,h),!1,h,h,h,h,h,!1,h,!1,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,!0,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,C.o,h)
t=a0.a.c
r=t.b.b
t=E.eiP(B.d(new D.e(r).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,t.goR())
r=new D.e(r).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
q=B.a([],y.o)
for(p=A.mXD(a0,S.fR(a0.a.c.d,u)),o=y.aF,n=0;n<3;++n){m=p[n].a
l=m[1]
k=m[2]
j=a0.a.c
i=B.mG(u)
i.D(0,j.d)
m=new S.lP(i,o).gag(0)===0?h:m[3]
q.push(new E.IP(m,h,new B.bZ(l,h,h,h,h,h,h,h,h,h,h,h,h,h),k,h))}w.push(H.bg(K.L,B.a([v,t,E.mhO(q,r)],s),K.aA,C.x,K.L,12,12,h))}if(e.gj8()>0){v=B.a([],s)
u=e.a
if(u!==L.fu)v.push(A.mrl(a0,new D.e(a0.a.c.b.b).uv(u),new A.kCF(a0)))
for(u=e.d,u=u.gaR(u);u.B();){t=u.gF()
v.push(A.mrl(a0,a0.a.c.ci(t),new A.kCG(a0,t)))}for(u=e.e,u=u.gaR(u);u.B();){t=u.gF()
v.push(A.mrl(a0,a0.a.c.d6(t),new A.kCH(a0,t)))}w.push(Ab.i2(v,K.au,8,8))}w.push(a0.aAR(new A.kCJ(g,d,a0)))
return E.mAV(A.aRO(B.i(w,C.k,I.f_r,C.b,C.j,12,C.c),h,x),f.gea())},
mrl(d,e,f){var x=null,w=B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.mAG(B.b2(T.e7,x,x,x,x,x,x,x,x,x,x,x,x,x),w,new A.kv3(f),!0)},
nFY(d){return new A.kz_(d)},
mXZ(d){var x
d.f.fX(K.dt)
x=d.a.c
new A.kAg().$1(x.c)
x.X()},
nG1(d,e){var x,w,v,u=null,t=e.a,s=y.N,r=B.ct([t],s),q=d.a.c,p=e.b,o=B.d(D.b_(p,q.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
q=q.ci(e.d)
x=d.a.c.b.b
w=x===F.ao?"\u060c ":" \xb7 "
x=B.d(q+w+new D.e(x).hP(e.f),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
q=d.a.c
if(q.e)q=S.fR(q.d,s).a.k(0,t)
else{q=q.as
q=(q==null?u:q.b.a)===t}v=E.BL(u,new A.kAj(d,e),q,!1,u,x,o,u,u)
o=d.c
o.toString
o=E.ca(o)
q=o==null?$.c5():o
o=d.a.c
if(o.e)o=v
else{o=o.b.b
x=y._
x=new E.bmK(v,B.a([new E.Lr(B.d(e.y?new D.e(o).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(o).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.kAk(d,r,e),B.b2(T.cM,u,u,u,u,u,u,u,u,u,u,u,u,u),!1)],x),B.a([new E.Lr(B.d(new D.e(d.a.c.b.b).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.kAl(d,r),B.b2(Aa.n6,u,u,u,u,u,u,u,u,u,u,u,u,u),!0)],x),new G.ax(t,y.O))
o=x}o=B.a([H.Q(o,1)],y.p)
x=d.a.c
if(x.e){t=S.fR(x.d,s).a.k(0,t)
o.push(new B.n(A0.bH,E.mhQ(new A.kAm(d,e),D.b_(p,d.a.c.b.b),t),u))}else{s=x.b.b
p=new D.e(s).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
o.push(A.nFb(d,r,p+(s===F.ao?"\u060c ":" \xb7 ")+t))}return new B.az(q.a.c,!0,H.C(o,C.h,u,C.b,C.j,0,u,u),u)},
bhE(d,e,f){var x=0,w=B.aq(y.H),v,u,t
var $async$bhE=B.ar(function(g,h){if(g===1)return B.an(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cR(),$async$bhE)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ao(v,w)}})
return B.ap($async$bhE,w)},
mXP(d,e){return A.bhE(d,e,new A.kA3(d,e))},
mXD(d,e){var x,w,v,u=e.gfa(e)&&J.nk(d.a.c.z.a[3],new A.kuZ(e)).cI(0,new A.kv_()),t=d.a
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
return B.a([new B.beX([!1,T.cM,x,new A.kv0(d,e,u)]),new B.beX([!1,AT.uy,new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),new A.kv1(d,e)]),new B.beX([!0,Aa.n6,new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),new A.kv2(d,e)])],y.q)},
e_N(d,e){var x=0,w=B.aq(y.H),v,u,t,s,r,q,p
var $async$e_N=B.ar(function(f,g){if(f===1)return B.an(g,w)
for(;;)switch(x){case 0:p=d.c
p.toString
v=d.a.c.b.b
u=new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben")
v=new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen")
t=B.a([],y.d)
for(s=y.P,r=0;r<3;++r){q=F.bn[r]
t.push(new E.OY(new B.O(D.b_(q.b,d.a.c.b.b),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),q.a,s))}x=2
return B.ae(E.nbx(t,v,p,u,y.N),$async$e_N)
case 2:q=g
x=q!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bhE(d,e,new A.kzC(d,e,q)),$async$e_N)
case 5:case 4:return B.ao(null,w)}})
return B.ap($async$e_N,w)},
nFb(d,e,f){var x,w,v,u,t,s,r=null,q=B.a([],y.V)
for(x=A.mXD(d,e),w=0;w<3;++w){v=x[w].a
u=v[2]
t=v[1]
s=v[0]
q.push(new E.BM(new B.O(u,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),v[3],new B.bZ(t,r,r,r,r,r,r,r,r,r,r,r,r,r),s))}return E.mAN(!0,new A.kuw(f),q,f)},
kxp(d){return A.nFz(d)},
nFz(d){var x=0,w=B.aq(y.H),v,u,t
var $async$kxp=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:u={}
t=d.a.c.c
u.a=t.a
u.b=t.d
u.c=t.e
u.d=t.b
v=d.c
v.toString
x=2
return B.ae(A.mtF(v,new A.kyk(u,d),y.H),$async$kxp)
case 2:return B.ao(null,w)}})
return B.ap($async$kxp,w)},
nFO(d){return new A.kyN(d)},
mtF(d,e,f){if(B.a4(d,C.af,y.w).w.a.a<600)return E.maL(e,d,f)
return E.ed3(new A.lqU(e),d,f)},
nI2(d){var x=d.a.c,w=x.w
x=d.Z3(new D.e(x.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"))
return A.aRO(d.aAR(new A.kUf(w,d)),null,x)},
mYz(d){var x=null,w=d.a.c.b.b,v=w===F.ao,u=E.ek9(B.b2(v?A1.mx:Y.n8,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kSP(d),new D.e(w).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")),t=H.Q(new B.n(C.cz,new G.a6(new A.kSQ(d),x),x),1)
return H.C(B.a([u,t,E.ek9(B.b2(v?Y.n8:A1.mx,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kSR(d),new D.e(w).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche"))],y.p),C.h,x,C.b,C.j,0,x,x)},
nHL(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0=a3.a.c,a1=a0.Q,a2=a0.n2(a1)
a0=a3.c
a0.toString
a0=B.U(a0,C.A)
a0=a0==null?d:a0.gT()
x=(a0==null?C.w:a0).a7(1)>=1.6
if(a2.length===0)return E.acp(C.aE,d,d,N.Dt,B.d(new D.e(a3.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d))
a0=a3.a.c.pQ(a1,a4)
w=B.a([],y.Q)
for(v=a3.a.c.nE(a1),u=v.length,t=y.p,s=0;s<v.length;v.length===u||(0,B.H)(v),++s){r=v[s]
q=new D.e(a3.a.c.b.b).oc(r)
p=a3.a.c
p=new D.e(p.b.b).b4(p.hD(a1)[B.b8(r)-1])
o=B.a([],t)
for(n=C.d.gaR(a2),m=new B.ma(n,new A.kSH(r));m.B();){l=n.gF()
k=a3.a.c.b.b
j=l.a
i=D.b_(j[3],k)
k=new D.e(k).h2(j[5])
h=new D.e(a3.a.c.b.b).h2(j[1])
g=a3.a.c
f=g.b.b===F.ao?"\u060c ":" \xb7 "
g=g.ci(j[4])
e=x?"\n"+new D.e(a3.a.c.b.b).b4(j[1]-j[5]):""
j=x?d:new B.O(new D.e(a3.a.c.b.b).b4(j[1]-j[5]),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
o.push(new E.CY(new B.O(i,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.O(k+"\u2013"+h+f+g+e,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),d,j,d,d,!1,d,I.egj,d))}w.push(new E.Lm(new B.O(q,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.O(p,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),B.i(o,C.k,d,C.b,C.j,0,C.c),d,d,r,d))}return E.mAC(w,a0,AX.dL,!0,new A.kSI(a3,a1),y.k)},
kSV(d){var x=0,w=B.aq(y.H),v,u
var $async$kSV=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:u=d.c
u.toString
x=2
return B.ae(A.mtF(u,new A.kSX(d),y.y),$async$kSV)
case 2:v=f
u=d.c
if(u!=null&&v===!0)E.maO(u,new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null)
return B.ao(null,w)}})
return B.ap($async$kSV,w)},
mYB(d){return new A.kT9(d)},
nHY(a9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0="Fieldwork Studio",a1="Erscheinungsbild",a2="System",a3="Standard",a4="Weekly target",a5="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",a6="Wochenziel",a7=a9.a.c.b,a8=a9.c
a8.toString
x=E.ca(a8)
if(x==null)x=$.c5()
a8=a9.a.c.b.b
w=D.b_(C.d.gai(F.bX).b,a8)
a8=a9.Z3(new D.e(a9.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"))
v=x.a
u=x.b
t=v.ax
s=y.p
v=E.bmh(B.i(B.a([B.d(new D.e(a9.a.c.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto").toUpperCase(),d,d,d,d,d,d,d,d,d,u.r.u(t),d,d,d,d,d),B.d(w,d,d,d,d,d,d,d,d,d,u.b.u(t),d,d,d,d,d),B.d(new D.e(a9.a.c.b.b).j(a0,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",a0),d,d,d,d,d,d,d,d,d,u.d.u(t),d,d,d,d,d)],s),C.v,d,C.b,C.j,6,C.c),v.at,d,!0,d,C.bp,d)
t=a9.a.c.b.b
u=B.d(new D.e(t).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
r=B.d("Stint",d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
u=B.i(B.a([v,E.OT(B.a([E.BL(d,d,!1,d,d,B.d(new D.e(t).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),r,d,d)],s),u,d),new B.a7(C.F,d,d,E.ka(B.d(new D.e(a9.a.c.b.b).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),AI.F4,!0,d,new A.kTJ(a9)),d)],s),C.k,d,C.b,C.j,16,C.c)
r=a9.a.c.b.b
t=E.cir(B.d(new D.e(r).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d))
v=new D.e(r).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de",a1)
r=new D.e(r).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de",a1)
q=a7.a
p=B.a([],y.c)
for(o=y.F,n=0;n<3;++n){m=L.iO[n]
l=new D.e(a9.a.c.b.b)
p.push(new E.IQ(m,new B.O([l.j(a2,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",a2),l.j("Light","\u0641\u0627\u062a\u062d","\u30e9\u30a4\u30c8","Hell"),l.j("Dark","\u062f\u0627\u0643\u0646","\u30c0\u30fc\u30af","Dunkel")][m.a],d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),o))}v=E.aRM(E.mhW(new A.kTK(a7),p,r,q,y.h),!0,d,d,v,!1)
r=a9.a.c.b.b
q=new D.e(r).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
p=a7.d
if(p==null)p=0
o=y.J
r=B.a([new E.pV(0,B.d(new D.e(r).j(a2,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",a2),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),o)],y.aZ)
l=y.i
k=B.ct([1,1.5,2],l)
j=a7.d
if(j!=null)k.E(0,j)
k=B.aM(k,k.$ti.c)
C.d.ng(k)
j=k.length
n=0
for(;n<k.length;k.length===j||(0,B.H)(k),++n){i=k[n]
h=new D.e(a9.a.c.b.b)
g=h.dI(C.i.a4(i*100))
f=g+"%"
r.push(new E.pV(i,new B.O(h.j(f,g+"\u066a",f,g+"\xa0%"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),o))}r=E.aRQ(d,r,q,new A.kTL(a7),p,l)
q=new D.e(a9.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache")
p=a7.b
o=B.a([],y.a)
for(l=y.Y,n=0;n<4;++n){e=F.ik[n]
o.push(new E.pV(e,new B.O(e.c,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),l))}q=E.aRQ(d,o,q,new A.kTM(a7),p,y.aa)
p=a9.a
o=p.c.b.b
l=new D.e(o).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte")
p=p.d
k=y.u
k=B.a([new E.pV(R.wU,B.d(new D.e(o).j(a3,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",a3),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),k),new E.pV(V.nO,B.d(new D.e(o).j("Comfortable","\u0645\u0631\u064a\u062d\u0629","\u3086\u3063\u305f\u308a","Komfortabel"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),k),new E.pV(R.hA,B.d(new D.e(o).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),k)],y.Z)
o=a9.a
p=E.aRQ(d,k,l,o.e,p,y.by)
o=o.c.b.b
l=new D.e(o).j(a4,a5,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a6)
k=a7.e
return A.aRO(new A.baf(!0,u,B.i(B.a([t,v,r,q,p,E.aRM(E.mAX(new A.kTO(a9),5,60,5,new A.kTP(a7),new D.e(o).j(a4,a5,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a6),k/60),!0,d,d,l,!1)],s),C.k,d,C.b,C.j,16,C.c),d),d,a8)},
mru(d,e){var x=e.a===C.H?0.17:0.05
x=B.y(e.r,e.w,x)
x.toString
return x},
nJN(d){var x,w=d.c
w.toString
x=E.ca(w)
if(x==null)x=$.c5()
w=d.cjz(new D.e(d.a.c.b.b).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),!0)
return A.aRO(d.aAR(new A.l3S(d,x)),null,w)},
nIQ(d,e){var x,w,v,u,t,s,r,q=null,p="Running timer",o="\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644",n="Timer l\xe4uft",m=d.c
m.toString
x=E.ca(m)
if(x==null)x=$.c5()
m=d.a.c
w=D.b_(e.b,m.b.b)
v=m.ci(e.d)
m=d.a.c.z.a[4]
m=m==null?q:m.b
u=e.a
t=m===u
m=d.c
m.toString
m=B.U(m,C.A)
m=m==null?q:m.gT()
s=(m==null?C.w:m).a7(1)>=1.6
if(t){if(s)m=1/0
else{m=d.c
m.toString
m=B.a4(m,C.af,y.w).w.a.a/3}r=new B.t(new B.E(0,m,0,1/0),A_.cO(C.J,E.mi_(B.d(new D.e(d.a.c.b.b).j(p,o,"\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d",n),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),N.bba),Z.aB),Av.l3)}else r=q
m=B.a([w,v],y.s)
if(t)m.push(new D.e(d.a.c.b.b).j(p,o,"\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d",n))
return P.bL(q,!1,new A.kWY(e,w,s,r,v,x.a,d),e.y,q,!0,q,!0,q,q,!1,new G.ax("plan-"+u,y.O),!0,C.r,!1,q,q,q,new A.kWZ(d,e),q,M.er,!1,q,C.d.aF(m,", "),q,q,q,q)},
nJh(a3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0=null,a1="action-first",a2=a3.c
a2.toString
x=E.ca(a2)
if(x==null)x=$.c5()
w=x.b
a2=a3.a.c
v=a2.z.a[4]
u=a2.jA("maya")
a2=v==null
t=!a2&&u!=null
s=x.a
r=t?s.ax:s.d
q=t?s.z:s.c
p=B.iB(a3.a.c.z.a[0])
s=!t
o=!1
if(s)if(p!=null){o=p.a
o=o[3]==="maya"&&o[1]===F.lL}n=o?p:a0
o=a3.a.c.gj9()
m=B.aO(o).l("aV<1>")
l=B.aM(new B.aV(o,new A.l_4(v),m),m.l("b4.E"))
o=a3.a
if(t){m=o.c
k=new D.e(m.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln")}else{m=o.c
k=new D.e(m.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")}j=new A.l_9(a3,k,l,x,w)
i=new A.l_6(n,a3,v,w,r)
h=B.bi(new E.mX(E.fw(a0,r,a0,a0,a0,a0,t?r:q,C.D,r,a0,a0,a0,C.D,a0,a0,C.l,0),a0,a0,As.nj),12,a0)
m=m.b
if(t){o.toString
o=new D.e(m.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft")}else{o.toString
o=new D.e(m.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")}m=y.p
g=H.C(B.a([h,H.Q(B.d(o.toUpperCase(),At.mT,a0,a0,a0,a0,a0,a0,a0,a0,w.r.u(r),a0,a0,a0,a0,a0),1)],m),C.h,a0,C.b,C.j,8,a0,a0)
o=a3.a
if(a2)f=i.$1(o.c.a.e.$0())
else{a2=o.c.jG(C.eB)
f=O.lz(new A.l_5(i),a3.a.c.a.e.$0(),a2,y.k)}a2=new A.l_7(a3,x,w)
o=t?"action-last":a1
e=a2.$4$primary(o,k,l.length===0?a0:j,s)
o=a3.a.c
d=a2.$4$primary(a1,new D.e(o.b.b).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),o.goV(),!0)
if(t){a2=a3.a.c.b.b
a2=D.b_(u.b,a2)}else{a2=a3.a
if(n==null)a2=new D.e(a2.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
else{a2=a2.c.b.b
a2=D.b_(n.a[4],a2)}}a2=B.a([g,f,B.d(a2,L.jC,a0,a0,a0,a0,a0,a0,a0,a0,w.c.u(r),a0,a0,a0,a0,a0)],m)
if(t){o=a3.a.c.ci(u.d)
o=B.kp(o," ","\xa0")
j=a3.a.c.b.b
i=j===F.ao?"\u060c ":" \xb7 "
a2.push(B.d(o+i+new D.e(j).oT(v.a),a0,a0,a0,a0,a0,a0,a0,a0,a0,w.f.u(r),a0,a0,a0,a0,a0))}else if(n!=null){o=a3.a.c
j=o.b.b
i=new D.e(j).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt")
j=j===F.ao?"\u060c ":" \xb7 "
a2.push(B.d(i+j+o.d6(n.a[3]),a0,a0,a0,a0,a0,a0,a0,a0,a0,w.f.u(r),a0,a0,a0,a0,a0))}if(s&&l.length===0)a2.push(B.d(new D.e(a3.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),a0,a0,a0,a0,a0,a0,a0,a0,a0,w.f.u(r),a0,a0,a0,a0,a0))
a2=B.a([A.mYQ(a3,"timer-well",E.bmh(B.i(a2,C.k,a0,C.b,C.j,6,C.c),q,a0,!0,a0,a0,a0))],m)
if(s)a2.push(e)
else a2.push(Ar.up(d,a0,a0,a0,e,8))
return B.i(a2,C.k,L.j2,C.cO,C.j,16,C.c)},
mYQ(d,e,f){var x,w=d.c
w.toString
w=E.ca(w)
x=(w==null?$.c5():w).w.a
return new B.n(new B.ai(0,0,x.a,x.b),f,new G.ax("today-"+e,y.O))},
mYO(d,e,f,g,h,i){var x,w=null,v=d.c
v.toString
v=E.ca(v)
x=(v==null?$.c5():v).a
return A.mYQ(d,e,P.bL(w,!1,new A.kX3(i,x,A.mru(d,x),h),w,w,!0,w,!0,w,w,!1,w,!0,C.r,!1,w,w,w,g,w,M.ag,!1,w,f,w,w,w,w))},
nJu(d,e){var x,w,v,u,t,s=d.c
s.toString
x=E.ca(s)
if(x==null)x=$.c5()
w=x.b
v=d.a.c.hD(e)
u=C.d.bT(v,new A.l03())
s=B.a([],y.bJ)
for(t=0;t<7;++t)s.push(B.T(B.am(e),B.aw(e),B.aF(e)+t,0,0,0,0))
return new G.a6(new A.l04(s,d,v,u,x.a.d,w,new A.l05(d,w),e),null)},
mTw(d,e){var x=B.U(d,C.A)
x=x==null?null:x.gT()
return e>=780*C.i.H((x==null?C.w:x).a7(1),1,1.4)},
m8X(d){var x=0,w=B.aq(y.l),v
var $async$m8X=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.n5W(),$async$m8X)
case 3:v=new A.bHv(d,null)
x=1
break
case 1:return B.ao(v,w)}})
return B.ap($async$m8X,w)},
bQ2:function bQ2(d,e,f){this.c=d
this.d=e
this.a=f},
bQi:function bQi(){var _=this
_.e=_.d=$
_.c=_.a=null},
i8G:function i8G(d){this.a=d},
i8H:function i8H(d){this.a=d},
i9a:function i9a(d){this.a=d},
i9b:function i9b(d){this.a=d},
idA:function idA(d,e){this.a=d
this.b=e},
idf:function idf(d,e,f){this.a=d
this.b=e
this.c=f},
ibj:function ibj(d){this.a=d},
ib8:function ib8(d){this.a=d},
ib9:function ib9(d,e){this.a=d
this.b=e},
iba:function iba(d,e){this.a=d
this.b=e},
ibi:function ibi(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
i9D:function i9D(d,e){this.a=d
this.b=e},
i9E:function i9E(d,e){this.a=d
this.b=e},
ibb:function ibb(d,e){this.a=d
this.b=e},
ibc:function ibc(d,e){this.a=d
this.b=e},
ibe:function ibe(d,e){this.a=d
this.b=e},
ibf:function ibf(d,e){this.a=d
this.b=e},
ibg:function ibg(d,e){this.a=d
this.b=e},
ibh:function ibh(d,e){this.a=d
this.b=e},
des:function des(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
c7V:function c7V(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
kPI:function kPI(d,e){this.a=d
this.b=e},
kPH:function kPH(d,e){this.a=d
this.b=e},
kPG:function kPG(d,e){this.a=d
this.b=e},
kPE:function kPE(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
kPC:function kPC(d){this.a=d},
kPD:function kPD(d,e,f){this.a=d
this.b=e
this.c=f},
kPB:function kPB(d,e,f){this.a=d
this.b=e
this.c=f},
kPF:function kPF(d,e){this.a=d
this.b=e},
jF6:function jF6(d){this.a=d},
kES:function kES(d){this.a=d},
kER:function kER(d){this.a=d},
kEr:function kEr(d){this.a=d},
kEe:function kEe(d){this.a=d},
kE1:function kE1(d){this.a=d},
kDL:function kDL(d){this.a=d},
kDK:function kDK(d,e){this.a=d
this.b=e},
kDI:function kDI(){},
kDG:function kDG(d,e){this.a=d
this.b=e},
kDJ:function kDJ(d){this.a=d},
kCW:function kCW(d){this.a=d},
kCX:function kCX(d,e){this.a=d
this.b=e},
kCM:function kCM(d){this.a=d},
kCD:function kCD(d){this.a=d},
kBd:function kBd(d){this.a=d},
kCE:function kCE(d){this.a=d},
kCF:function kCF(d){this.a=d},
kBc:function kBc(){},
kCG:function kCG(d,e){this.a=d
this.b=e},
kBb:function kBb(d){this.a=d},
kCH:function kCH(d,e){this.a=d
this.b=e},
kBa:function kBa(d){this.a=d},
kCJ:function kCJ(d,e,f){this.a=d
this.b=e
this.c=f},
kv3:function kv3(d){this.a=d},
kz_:function kz_(d){this.a=d},
kAg:function kAg(){},
kAj:function kAj(d,e){this.a=d
this.b=e},
kAk:function kAk(d,e,f){this.a=d
this.b=e
this.c=f},
kAi:function kAi(d,e,f){this.a=d
this.b=e
this.c=f},
kAl:function kAl(d,e){this.a=d
this.b=e},
kAm:function kAm(d,e){this.a=d
this.b=e},
kA3:function kA3(d,e){this.a=d
this.b=e},
kzU:function kzU(d,e){this.a=d
this.b=e},
kuZ:function kuZ(d){this.a=d},
kv_:function kv_(){},
kv0:function kv0(d,e,f){this.a=d
this.b=e
this.c=f},
kuT:function kuT(d,e,f){this.a=d
this.b=e
this.c=f},
kv1:function kv1(d,e){this.a=d
this.b=e},
kv2:function kv2(d,e){this.a=d
this.b=e},
kzC:function kzC(d,e,f){this.a=d
this.b=e
this.c=f},
kuw:function kuw(d){this.a=d},
kyN:function kyN(d){this.a=d},
kyk:function kyk(d,e){this.a=d
this.b=e},
kye:function kye(d){this.a=d},
kyd:function kyd(d,e){this.a=d
this.b=e},
kxX:function kxX(d,e){this.a=d
this.b=e},
kxF:function kxF(d,e){this.a=d
this.b=e},
kxY:function kxY(d,e){this.a=d
this.b=e},
kxE:function kxE(d,e){this.a=d
this.b=e},
kxZ:function kxZ(d,e){this.a=d
this.b=e},
kxD:function kxD(d,e){this.a=d
this.b=e},
ky_:function ky_(d,e){this.a=d
this.b=e},
kxC:function kxC(d,e){this.a=d
this.b=e},
ky1:function ky1(d,e,f){this.a=d
this.b=e
this.c=f},
kxB:function kxB(d){this.a=d},
ky2:function ky2(d,e){this.a=d
this.b=e},
lqU:function lqU(d){this.a=d},
kUf:function kUf(d,e){this.a=d
this.b=e},
kU8:function kU8(d,e){this.a=d
this.b=e},
kU5:function kU5(d){this.a=d},
kSP:function kSP(d){this.a=d},
kSQ:function kSQ(d){this.a=d},
kSO:function kSO(){},
kSR:function kSR(d){this.a=d},
kSI:function kSI(d,e){this.a=d
this.b=e},
kSH:function kSH(d){this.a=d},
kT9:function kT9(d){this.a=d},
kSX:function kSX(d){this.a=d},
kSW:function kSW(d){this.a=d},
kTJ:function kTJ(d){this.a=d},
kTK:function kTK(d){this.a=d},
kTr:function kTr(d,e){this.a=d
this.b=e},
kTL:function kTL(d){this.a=d},
kTq:function kTq(d,e){this.a=d
this.b=e},
kTM:function kTM(d){this.a=d},
kTp:function kTp(d,e){this.a=d
this.b=e},
kTO:function kTO(d){this.a=d},
kTP:function kTP(d){this.a=d},
kTo:function kTo(d,e){this.a=d
this.b=e},
bQv:function bQv(d,e){this.c=d
this.a=e},
dfM:function dfM(){this.d=$
this.c=this.a=null},
ihu:function ihu(d){this.a=d},
ih1:function ih1(d){this.a=d},
igv:function igv(d,e){this.a=d
this.b=e},
ih2:function ih2(d){this.a=d},
igt:function igt(d,e){this.a=d
this.b=e},
ih4:function ih4(d){this.a=d},
igs:function igs(d,e){this.a=d
this.b=e},
ih5:function ih5(d,e,f){this.a=d
this.b=e
this.c=f},
l3S:function l3S(d,e){this.a=d
this.b=e},
l2V:function l2V(d,e){this.a=d
this.b=e},
l2x:function l2x(){},
l2y:function l2y(d){this.a=d},
l2z:function l2z(d,e){this.a=d
this.b=e},
l2A:function l2A(d){this.a=d},
l3h:function l3h(){},
kWZ:function kWZ(d,e){this.a=d
this.b=e},
kWY:function kWY(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
l_4:function l_4(d){this.a=d},
l_9:function l_9(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
l_h:function l_h(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
l_g:function l_g(d){this.a=d},
l_f:function l_f(d){this.a=d},
l_c:function l_c(d,e){this.a=d
this.b=e},
l_a:function l_a(d,e,f){this.a=d
this.b=e
this.c=f},
l_d:function l_d(d){this.a=d},
l_e:function l_e(d){this.a=d},
l_b:function l_b(d,e){this.a=d
this.b=e},
l_6:function l_6(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
l_5:function l_5(d){this.a=d},
l_7:function l_7(d,e,f){this.a=d
this.b=e
this.c=f},
l_8:function l_8(d,e){this.a=d
this.b=e},
kX3:function kX3(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
l03:function l03(){},
l05:function l05(d,e){this.a=d
this.b=e},
l06:function l06(d,e){this.a=d
this.b=e},
l04:function l04(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
l02:function l02(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
b9D:function b9D(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
c66:function c66(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
bh4:function bh4(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
kck:function kck(){},
kcf:function kcf(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
kcd:function kcd(d){this.a=d},
kce:function kce(d){this.a=d},
kcj:function kcj(d){this.a=d},
kcg:function kcg(d){this.a=d},
kch:function kch(d){this.a=d},
kci:function kci(d){this.a=d},
kcn:function kcn(d){this.a=d},
kcm:function kcm(d){this.a=d},
kcl:function kcl(d,e){this.a=d
this.b=e},
kcc:function kcc(d){this.a=d},
kc9:function kc9(d){this.a=d},
kcb:function kcb(){},
kca:function kca(d){this.a=d},
kco:function kco(d){this.a=d},
baf:function baf(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
hPe:function hPe(d){this.a=d},
bHv:function bHv(d,e){this.c=d
this.a=e},
cVK:function cVK(d){var _=this
_.d=$
_.e=d
_.f=!1
_.c=_.a=null},
hgp:function hgp(d){this.a=d},
hgB:function hgB(d,e){this.a=d
this.b=e},
hg4:function hg4(d,e){this.a=d
this.b=e},
hfX:function hfX(d,e,f){this.a=d
this.b=e
this.c=f},
hg3:function hg3(d,e){this.a=d
this.b=e},
hfK:function hfK(d){this.a=d},
hfL:function hfL(d){this.a=d},
d9I:function d9I(){},
hWO:function hWO(d){this.a=d},
dVx:function dVx(d){this.a=d},
aRO(d,e,f){return new E.OX(d,f,e,null)},
mhY(d,e,f,g,h,i,j){return new E.OZ(g,i,j,d,h,!0,e,null,null,f,null)}},I,E,N,A1,A2,Ac,AL,AM,Ad,AN,AO,AP,AQ,AR,AS,AT,AU,AV,V,AW,AX,T,R,W,X
J=c[1]
B=c[0]
C=c[2]
Ae=c[353]
G=c[343]
Y=c[959]
Af=c[764]
Ag=c[390]
Ah=c[340]
Z=c[438]
Ai=c[957]
S=c[342]
Aj=c[401]
Ak=c[336]
O=c[226]
Al=c[171]
L=c[921]
D=c[233]
Am=c[306]
A3=c[181]
An=c[268]
Ao=c[207]
A4=c[309]
Ap=c[498]
F=c[918]
Aq=c[293]
A_=c[332]
Q=c[206]
A5=c[924]
Ar=c[165]
U=c[195]
As=c[950]
At=c[951]
Au=c[337]
A6=c[725]
Av=c[929]
P=c[328]
A7=c[325]
A8=c[354]
Aw=c[202]
Ax=c[949]
Ay=c[927]
Az=c[926]
A0=c[366]
AA=c[928]
A9=c[247]
AB=c[423]
AC=c[522]
Aa=c[861]
Ab=c[297]
AD=c[249]
AE=c[194]
H=c[341]
K=c[363]
AF=c[255]
M=c[346]
AG=c[223]
AH=c[215]
AI=c[948]
AJ=c[315]
AK=c[938]
A=a.updateHolder(c[30],A)
I=c[956]
E=c[54]
N=c[495]
A1=c[958]
A2=c[965]
Ac=c[962]
AL=c[954]
AM=c[955]
Ad=c[481]
AN=c[290]
AO=c[607]
AP=c[964]
AQ=c[319]
AR=c[453]
AS=c[963]
AT=c[967]
AU=c[961]
AV=c[960]
V=c[966]
AW=c[111]
AX=c[618]
T=c[595]
R=c[932]
W=c[313]
X=c[365]
A.chw.prototype={
h(d){var x,w,v=E.ca(d)
if(v==null)v=$.c5()
x=y.L
v=E.yk(new Am.v(B.a([null,v.dx],x),C.l),C.LS)
w=E.ca(d)
return new B.u(v.a,null,new E.aMZ(this.e,!1,this.d,B.a([null,(w==null?$.c5():w).dx],x),new A.eiw(this),null),null)}}
A.cin.prototype={
h(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=null,h=E.ca(d)
if(h==null)h=$.c5()
x=B.a4(d,C.af,y.w).w.a.a
w=j.r
v=w.length===0
u=!v&&x<600&&j.d
t=G.zK(B.J(i,i,i,j.c,!0,i,i,i,i,i,!1,i,!0,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,C.o,i),d,u,!1,!1,!1)
s=B.a([],y.p)
s.push(H.Q(t,1))
r=B.i(s,C.k,i,C.b,C.j,0,C.c)
if(v)return new B.az(h.a.b,!0,r,i)
v=E.ca(d)
v=E.qJ((v==null?$.c5():v).ay.d)
s=E.ca(d)
s=E.qJ((s==null?$.c5():s).ay.d)
if(x<600)q=M.br
else q=x<1024?M.cP:M.c3
p=B.a([],y.T)
for(o=w.length,n=0;n<w.length;w.length===o||(0,B.H)(w),++n){m=w[n]
l=m.c
k=E.mp(l)
if(k==null)k=""
p.push(new P.dW(k,m.a,l,!0,m))}return new B.az(h.a.b,!0,AJ.uU(r,E.nae(),p,q,i,i,E.mAZ(j.y,i),new P.ce(v.a,s.b),j.x,j.w,j.d),i)}}
A.bQ2.prototype={
p(){return new A.bQi()}}
A.bQi.prototype={
geo(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.b_(x.as.b.b,w)
v=this.d=new H.cB(new B.dC(w,C.cJ,C.bF),$.a3())}return v},
gj0(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.b_(x.as.b.c,w)
v=this.e=new H.cB(new B.dC(w,C.cJ,C.bF),$.a3())}return v},
m(){var x=this.geo(),w=$.a3()
x.k1$=w
x.id$=0
x=this.gj0()
x.k1$=w
x.id$=0
this.R()},
cbm(){var x=this,w=null,v=x.a
if(v.c.a.c.jS(v.d).length===0)return E.acp(C.aE,w,w,N.Dt,B.d(new D.e(x.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
v=x.a
return new O.re(v.c.a.c,v.d,new A.i8G(x),new A.i8H(x),L.kZ,w)},
b1U(){return new AE.tz(new A.i9a(this),new A.i9b(this),null)},
cj(){var x=0,w=B.aq(y.H),v=this
var $async$cj=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cR(),$async$cj)
case 2:if(e&&v.c!=null)v.a.c.a.c.fv(null)
return B.ao(null,w)}})
return B.ap($async$cj,w)},
h(d){return new B.bx(new A.idA(this,d),null,this.a.c.a.c,null)}}
A.des.prototype={
h(d){var x=this.d.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),w=this.c,v=w.b,u=B.T(2020,1,1,0,0,0,0),t=B.T(2040,12,31,0,0,0,0)
return E.mAK($.dz(),this.e,u,x,t,w.grr(),v.f)}}
A.c7V.prototype={
h(d){var x,w=this,v=null,u=B.d(w.c,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),t=B.U(d,C.A)
t=t==null?v:t.gT()
t=(t==null?C.w:t).a7(1)>=1.6?B.d(w.e.h2(w.d),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v):v
x=B.U(d,C.A)
x=x==null?v:x.gT()
x=(x==null?C.w:x).a7(1)>=1.6?v:w.e.h2(w.d)
return E.BL(v,new A.kPI(w,d),!1,v,v,t,u,v,x)}}
A.bQv.prototype={
p(){return new A.dfM()}}
A.dfM.prototype={
gcn(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dz()
v=O.uG(x.i(0,B.T(B.am(w),B.aw(w),B.aF(w)+(1-B.b8(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aJ()
u.d=v
t=v}return t},
m(){var x=this.gcn()
x.k1$=$.a3()
x.id$=0
this.R()},
h(d){return new B.bx(new A.ihu(this),null,this.gcn(),null)}}
A.b9D.prototype={
h(d){var x=B.c_([1,new Aw.zB(this.e)],y.S,y.bA)
return A7.lA(null,B.a([new A7.fo(null,null,B.a([this.c,C.an,this.d],y.p))],y.aY),x,A8.dz,A8.fC)}}
A.c66.prototype={
p(){var x=null,w=y.z
return new A.bh4(new B.ak(x,y.r),new H.cB(K.bt,$.a3()),new B.ak(x,w),new B.ak(x,w),new B.ak(x,w),new B.ak(x,w))}}
A.bh4.prototype={
gfL(){var x=this.d
return x===$?this.d=Al.B1(new A.kck()):x},
m(){var x=this.f
x.k1$=$.a3()
x.id$=0
this.R()},
cl5(d,e,f,g){var x=this.c
x.toString
return E.ed3(new A.kcf(d,null,f,e,!0),x,y.y)},
cR(){var x=0,w=B.aq(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$cR=B.ar(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.as
if((p==null?null:p.gi8())!==!0){v=!0
x=1
break}if(r.r){v=!1
x=1
break}r.r=!0
u=3
p=r.c
p.toString
x=6
return B.ae(E.ed3(new A.kcj(r),p,y.y),$async$cR)
case 6:q=e
p=!1
if(r.c!=null)if(q!=null)p=!q||r.a.c.jI()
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
case 5:case 1:return B.ao(v,w)
case 2:return B.an(t.at(-1),w)}})
return B.ap($async$cR,w)},
bJ(d){return this.bhy(d)},
bhy(d){var x=0,w=B.aq(y.H),v,u=this,t
var $async$bJ=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(u.cR(),$async$bJ)
case 3:if(!f||u.c==null){x=1
break}t=u.a.c
x=t.as!=null?4:5
break
case 4:t.fv(null)
x=6
return B.ae($.aE.gpH(),$async$bJ)
case 6:case 5:if(u.c!=null)u.a.c.fm(d)
case 1:return B.ao(v,w)}})
return B.ap($async$bJ,w)},
dE(d){return this.czb(d)},
czb(d){var x=0,w=B.aq(y.H),v=this,u,t
var $async$dE=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:u=v.a.c.as
u=u==null?null:u.b.a
t=u!==d.a
if(t){x=2
break}else f=t
x=3
break
case 2:x=4
return B.ae(v.cR(),$async$dE)
case 4:f=f&&v.c!=null
case 3:if(f)v.a.c.fv(d)
return B.ao(null,w)}})
return B.ap($async$dE,w)},
hC(){var x=this,w=x.a.c,v=!1
if(w.f)if(!x.r)if(w.r===F.dg){w=w.as
w=(w==null?null:w.gi8())===!0&&x.a.c.jI()}else w=v
else w=v
else w=v
if(w){Ao.xl()
w=x.gfL()
v=x.c
v.toString
w=$.aE.CW$.x.v(0,w.c)
if(w==null)w=v
E.maO(w,new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),null,null)}},
eK(){var x=0,w=B.aq(y.H),v=this,u
var $async$eK=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bJ(F.bm),$async$eK)
case 2:if(v.c!=null&&v.a.c.r===F.bm){u=v.a.c
u.fm(F.bm)
u.CW=0
u.X()}return B.ao(null,w)}})
return B.ap($async$eK,w)},
ig(){var x=0,w=B.aq(y.H),v,u=this,t,s
var $async$ig=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:s=u.a.c
if(!s.f||u.r||s.CW!=null){x=1
break}s=u.c
s.toString
x=3
return B.ae(E.ed3(new A.kcn(u),s,y.g),$async$ig)
case 3:t=e
if(u.c!=null)if(t!=null)t.b.$0()
case 1:return B.ao(v,w)}})
return B.ap($async$ig,w)},
avW(d,e,f){var x,w,v,u,t,s=this,r=null,q="Commands",p=B.d(d,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),o=B.a([],y.p)
if(e){x=s.a.c
o.push(A.eiv(AL.uC,x.gea(),new D.e(x.b.b).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")))}if(f)o.push(A.eiv(AM.Bo,s.giz(),new D.e(s.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")))
x=f?s.z:r
w=s.c
w.toString
w=B.a4(w,C.af,y.w).w
v=s.c
v.toString
v=B.U(v,C.A)
v=v==null?r:v.gT()
v=(v==null?C.w:v).a7(1)
u=s.glm()
t=s.a
o.push(new G.cp(w.a.a/v>=240?new B.n(A0.bH,E.eiP(B.d(new D.e(t.c.b.b).j(q,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),r,u),r):A.eiv(Ad.jf,u,new D.e(t.c.b.b).j(q,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")),x))
return E.eiu(o,r,p)},
Z3(d){return this.avW(d,!1,!1)},
avV(d,e){return this.avW(d,e,!1)},
cjz(d,e){return this.avW(d,!1,e)},
h(d){return new B.bx(new A.kcc(this),null,this.a.c,null)},
aAR(d){var x,w,v,u=null,t=this.a.c
switch(t.y.a){case 1:t=d.$0()
break
case 0:t=B.J(u,u,u,I.c3R,!1,u,u,u,u,u,!1,u,!1,u,u,u,u,u,u,u,u,u,u,u,u,u,new D.e(t.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen"),u,u,!0,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,C.o,u)
break
case 2:x=t.b.b
w=B.d(new D.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
x=B.d(new D.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=this.c
v.toString
w=E.acp(B.a([E.Ll(!1,B.d(P.S(v).gi4(),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,t.gea())],y.p),u,x,N.agD,w)
t=w
break
default:t=u}return t},
aDH(d){var x,w,v,u,t,s=this,r="Hours logged",q="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",p="Erfasste Stunden",o=B.a([],y.s)
for(x=0;x<7;++x){w=s.a.c.b.b
v=B.T(B.am(d),B.aw(d),B.aF(d)+x,0,0,0,0)
o.push(w===F.ao?F.cq[B.b8(v)-1]:new D.e(w).gcw()[B.b8(v)-1])}w=new D.e(s.a.c.b.b).j(r,q,"\u8a18\u9332\u3057\u305f\u6642\u9593",p)
v=B.a([],y.cw)
for(u=s.a.c.hD(d),t=0;t<7;++t)v.push(u[t]/60)
u=s.c
u.toString
u=E.ca(u)
w=B.a([new E.BO(w,v,(u==null?$.c5():u).a.d)],y.bO)
v=new D.e(s.a.c.b.b).j(r,q,"\u8a18\u9332\u3057\u305f\u6642\u9593",p)
u=s.c
u.toString
u=B.U(u,C.A)
u=u==null?null:u.gT()
return E.mAE(132+56*C.i.H((u==null?C.w:u).a7(1)-1,0,1),o,v,w,new Ah.qw("","",null,new A.kco(s)))}}
A.baf.prototype={
h(d){return new G.a6(new A.hPe(this),null)}}
A.bHv.prototype={
p(){return new A.cVK(new B.ak(null,y.K))}}
A.cVK.prototype={
gvQ(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.pd()
w=O.v6(x,v.a.c,$.nhe())
w.dt()
v.d!==$&&B.aJ()
v.d=w
u=w}return u},
m(){this.gvQ().m()
this.R()},
h(d){return new B.bx(new A.hgp(this),null,this.gvQ().b,null)}}
A.d9I.prototype={
mO(d){return C.d.co(L.io,new A.hWO(d))},
f5(d){var x=d.ghL()==="en"?N.agK:new A.dVx(new D.e(AW.h0G(d.ghL())))
return new B.hA(x,y.ak)},
mC(d){return!1}}
A.dVx.prototype={
a1v(d){var x=this.a,w=d===1,v=w?"1 row":""+d+" rows",u=x.dI(d),t=""+d
w=w?"1 Zeile":t+" Zeilen"
return x.j(v,"\u0639\u062f\u062f \u0627\u0644\u0635\u0641\u0648\u0641: "+u,t+"\u884c",w)}}
var z=a.updateTypes(["~(ki)","z(h7)","Lp(c)","bI<~>()","a_R(c)","a6()","ack(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dV?,l,+(l,l,l,l)),z,ji))","ba(c,cB,~()?)","Dy<~>(fQ)","a6(c,b?)","kz<l>(c,E)","acl<~>(b(c))","OX(c)","da(c,f,z,v)","ky<a8?>(c,b?)","acj(c,~(),z)","~(eo)","~(en)","ev(c,E)","~(ep)","~(ek)","l(r,fz)","aRN(c,iI<aX>)","CY(c,W<V>,b?)","~(bY)","hr(c,b?)","mX(c,b?)","BN(c,bY,W<V>)","mX(c,W<V>,b?)","b(l,l,l,uS)","~()","a_W(b)","bx(c,e1)","~(Ew)","l(r,l,fz)","ach(c,b?)","GB(dE)","~(qx)","~(eR)"])
A.eiw.prototype={
$4(d,e,f,g){var x=null,w=g.gao()
if(w==null)w=24
return B.R(B.bB(this.a.c,new B.bf(w,x,x,x,x,e,x,x,x)),x,x)},
$S:z+13}
A.i8G.prototype={
$2(d,e){var x=null,w=this.a.c
w.toString
w=E.ca(w)
return B.d(e,x,x,x,x,x,x,x,x,x,(w==null?$.c5():w).b.f,C.a1,x,x,x,x)},
$S:61}
A.i8H.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.b_(t[5],u)
x=t[2]
w=x==="maya"?M.cC:M.fp
x=v.d6(x)
v=t[0]
return E.nkn(null,e.c,x,w,t[3],u,v)},
$S:z+6}
A.i9a.prototype={
$1(d){var x=this.a.a
return x.c.a.c.ms(x.d,d)},
$S:1}
A.i9b.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return H.C(B.a([H.Q(E.Ls(x,!1,e,x,!0,x,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,!1,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x),1),E.ek9(Ai.pK,f,new D.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"))],y.p),C.ct,x,C.b,C.j,12,x,x)},
$S:z+7}
A.idA.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bx(new A.idf(x,v,this.b),null,v,null)},
$S:11}
A.idf.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g="Estimate (minutes)",f="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",e="Sch\xe4tzung (Minuten)",d="Priority",a0="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a1="Priorit\xe4t",a2="Erledigt",a3="Reminder",a4="Erinnerung",a5=this.a,a6=this.b,a7=a5.a.c.a.c.jS(a6.b.a),a8=a5.a.c.a.c.x===F.h8,a9=B.a4(this.c,C.af,y.w).w.a.a>=600,b0=a6.b,b1=a6.c?a6.jB(new D.e(a5.a.c.a.c.b.b)):C.dI,b2=a5.a,b3=b2.c.a.c.b.b,b4=B.d(new D.e(b3).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
b3=E.eiu(C.aE,A.eiv(B.b2(b3===F.ao?A1.mx:Y.n8,h,h,h,h,h,h,h,h,h,h,h,h,h),a5.gik(),new D.e(b3).j("Back","\u0631\u062c\u0648\u0639","\u623b\u308b","Zur\xfcck")),b4)
if(a8){b4=a9?h:a5.b1U()
x=b4
b4=b2
b2=x}else{b2=a6.gi8()?a5.a.c.giq():h
b4=a5.a
b2=E.Ll(!1,B.d(new D.e(b4.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,h,b2)}b4=b4.c.a.c
w=b4.x
b4=b4.b.b
v=y.p
b4=B.a([E.mhZ(new A.ib8(a5),w.a,B.a([B.d(new D.e(b4).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),B.d(new D.e(b4).q8(a7.length),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)],v))],v)
if(a8){a6=B.a([a5.cbm()],v)
if(a9)a6.push(a5.b1U())
C.d.D(b4,a6)}else{w=E.mi_(B.d(b0.a,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),N.agE)
u=new D.e(a5.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=E.Ls(h,!1,a5.geo(),h,!0,b1.v(0,"title"),h,h,h,h,h,h,h,h,u,1,h,!1,new A.ib9(a5,a6),h,h,h,h,h,h,h)
t=new D.e(a5.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
t=E.Ls(h,!1,a5.gj0(),h,!0,h,h,h,h,h,h,h,h,h,t,5,3,!1,new A.iba(a5,a6),h,h,h,h,h,h,h)
s=a5.a.c.a.c.b.b
r=b1.v(0,"due")
q=new D.e(a5.a.c.a.c.b.b).j(g,f,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e)
p=b1.v(0,"estimate")
o=a5.a.c.a.c.b.b
q=E.aRM(new B.a7(C.F,h,h,E.mB2(480,5,new A.ibb(a6,b0),new D.e(o).j(g,f,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e),b0.r),h),!0,p,h,q,!1)
p=new D.e(o).j(d,a0,"\u512a\u5148\u5ea6",a1)
o=new D.e(o).j(d,a0,"\u512a\u5148\u5ea6",a1)
n=B.a([],y.G)
for(m=y.X,l=0;l<3;++l){k=L.jn[l]
j=new D.e(a5.a.c.a.c.b.b)
n.push(new E.IQ(k,new B.O([j.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),j.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),j.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][k.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m))}p=E.aRM(E.mhW(new A.ibc(a6,b0),n,o,b0.w,y.W),!0,h,h,p,!1)
o=new D.e(a5.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
n=B.a([],v)
for(m=b0.x.a,l=0;l<3;++l){i=F.i_[l]
j=new D.e(a5.a.c.a.c.b.b)
n.push(new E.bml(new B.O([j.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),j.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),j.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][i.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m.k(0,i),new A.ibe(a6,i),h,h))}o=E.aRM(Ab.i2(n,K.au,8,8),!0,h,h,o,!1)
n=a5.a.c.a.c.b.b
m=b0.z
n=B.a([E.BL(h,h,!1,h,h,h,B.d(new D.e(n).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",a2),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),E.mhQ(new A.ibf(a6,b0),new D.e(n).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",a2),b0.y),h),E.BL(h,h,!1,h,h,h,B.d(new D.e(n).j(a3,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",a4),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),E.mB4(new A.ibg(a6,b0),new D.e(n).j(a3,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",a4),m),h)],v)
if(m){m=a5.a.c.a.c.b.b
n.push(new A.c7V(new D.e(m).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),b0.Q,new D.e(m),new A.ibh(a6,b0),h))}C.d.D(b4,B.a([new B.a7(C.F,h,h,w,h),u,t,new G.a6(new A.ibi(a5,b0,b1,a6),h),new A.des(a6,new D.e(s),r,h),q,p,o,E.OT(n,h,h)],v))}return H.q4(!1,A.aRO(B.i(b4,C.k,h,C.b,C.j,16,C.c),b2,b3),new A.ibj(a5),y.cM)},
$S:z+14}
A.ibj.prototype={
$2(d,e){if(!d)this.a.cj()},
$S:83}
A.ib8.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=AV.lX[d]
x.X()
return null},
$S:2}
A.ib9.prototype={
$1(d){return this.b.pq(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iba.prototype={
$1(d){return this.b.pm(d,this.a.a.c.a.c.b.b)},
$S:1}
A.ibi.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=B.a4(d,C.af,y.w).w,j=e.b
if(j>=600){x=B.U(d,C.A)
x=x==null?l:x.gT()
w=(x==null?C.w:x).a7(1)<1.5}else w=!1
if(!(k.a.a<600))j=C.i.H(w?(j-16)/2:j,0,320)
k=m.a
x=new D.e(k.a.c.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
v=y.s
u=B.a([],v)
for(t=0;t<3;++t)u.push(F.bn[t].a)
s=m.b
r=m.c
q=m.d
p=y.N
u=E.mhS(k.a.c.a.c.gl3(),l,r.v(0,"project"),l,x,new A.i9D(q,s),u,s.d,p)
x=k.a.c.a.c.b.b
o=new D.e(x).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=new D.e(x).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
x=new D.e(x).j("No matching teammates","\u0644\u0627 \u064a\u0648\u062c\u062f \u0632\u0645\u0644\u0627\u0621 \u0645\u0637\u0627\u0628\u0642\u0648\u0646","\u4e00\u81f4\u3059\u308b\u30e1\u30f3\u30d0\u30fc\u306f\u3044\u307e\u305b\u3093","Keine passenden Teammitglieder")
v=B.a([],v)
for(t=0;t<5;++t)v.push(F.bX[t].a)
return H.bg(K.L,B.a([new B.u(j,l,u,l),new B.u(j,l,E.mhS(k.a.c.a.c.gl2(),x,r.v(0,"assignee"),n,o,new A.i9E(q,s),v,s.e,p),l)],y.p),K.au,C.x,K.L,16,16,l)},
$S:z+18}
A.i9D.prototype={
$1(d){var x=this.a
x.b=this.b.p7(d)
x.X()
return null},
$S:1}
A.i9E.prototype={
$1(d){var x=this.a
x.b=this.b.p0(d)
x.X()
return null},
$S:1}
A.ibb.prototype={
$1(d){var x=this.a
x.b=this.b.p5(d)
x.X()
return null},
$S:2}
A.ibc.prototype={
$1(d){var x=this.a
x.b=this.b.p6(d)
x.X()
return null},
$S:z+19}
A.ibe.prototype={
$1(d){return this.a.o2(this.b)},
$S:3}
A.ibf.prototype={
$1(d){var x=this.a
x.b=this.b.nR(d)
x.X()
return null},
$S:26}
A.ibg.prototype={
$1(d){var x=this.a
x.b=this.b.ob(d)
x.X()
return null},
$S:3}
A.ibh.prototype={
$1(d){var x=this.a
x.b=this.b.p8(d)
x.X()
return null},
$S:2}
A.kPI.prototype={
$0(){return this.bgZ()},
bgZ(){var x=0,w=B.aq(y.H),v=this,u,t,s,r
var $async$$0=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:t={}
s=v.a
r=s.d
t.a=new E.Lu(C.q.cs(r,60),C.q.a5(r,60))
r=v.b
x=2
return B.ae(E.maL(new A.kPH(t,s),r,y.j),$async$$0)
case 2:u=e
if(r.e!=null&&u!=null)s.f.$1(u.a*60+u.b)
return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.kPH.prototype={
$1(d){var x=null,w=this.b
return E.cis(new A9.fg(new A.kPG(this.a,w),x),x,x,B.d(w.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))},
$S:z+2}
A.kPG.prototype={
$2(d,e){var x,w,v,u,t=null,s=y.p,r=B.a([],s)
for(x=[!0,!1],w=this.a,v=this.b,u=0;u<2;++u)r.push(new B.aH(new A.kPE(w,v,x[u],e),t))
return B.i(B.a([H.bg(K.L,r,K.au,C.x,K.L,8,16,t),E.Ll(!1,B.d(P.S(d).gn1(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,t,new A.kPF(w,d))],s),C.k,t,C.b,C.j,16,C.c)},
$S:128}
A.kPE.prototype={
$1(d){var x,w,v,u=this,t=null,s=P.S(d),r=u.c,q=r?s.gex():s.geL(),p=B.d(q,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),o=r?24:60,n=y.S,m=J.kx(o,n)
for(x=0;x<o;++x)m[x]=x
w=u.a
v=w.a
v=r?v.a:v.b
return B.i(B.a([new E.aRJ(p,!0,t,t),E.mB7(m,new A.kPC(u.b),new A.kPD(w,u.d,r),q,v,100,n)],y.p),C.v,t,C.b,C.f,0,C.c)},
$S:199}
A.kPC.prototype={
$1(d){var x=this.a.e
return C.z.dW(x.dI(d),2,x.dI(0))},
$S:23}
A.kPD.prototype={
$1(d){return this.b.$1(new A.kPB(this.a,this.c,d))},
$S:2}
A.kPB.prototype={
$0(){var x=this,w=x.b,v=w?x.c:x.a.a.a
w=w?x.a.a.b:x.c
return x.a.a=new E.Lu(v,w)},
$S:0}
A.kPF.prototype={
$0(){var x=this.a.a
B.aD(this.b,!1).aU(x)
return null},
$S:0}
A.jF6.prototype={
$1(d){return new D.e(this.a.a.c.b.b).b4(C.i.a4(d))},
$S:4}
A.kES.prototype={
$1(d){var x=this.a.e.gbc()
return x==null?null:x.iN()},
$S:95}
A.kER.prototype={
$1(d){return Ak.B_(new A.kEr(this.a),C.ad,null,C.ad,y.H)},
$S:z+8}
A.kEr.prototype={
$3(d,e,f){var x=this.a
return new B.bx(new A.kEe(x),null,x.a.c,null)},
$S:303}
A.kEe.prototype={
$2(d,e){return new G.a6(new A.kE1(this.a),null)},
$S:z+9}
A.kE1.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.wK(new A.kDG(w,x),new A.kDI(),new A.kDJ(w),new A.kDK(w,x),484,new A.kDL(w),v,null,y.N)},
$S:z+10}
A.kDL.prototype={
$1(d){if(d==null)this.a.a.c.fv(null)},
$S:63}
A.kDK.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.gfL()
if(AD.Ne(B.a4(d,C.af,y.w).w.a.a).a>=2){x=E.ca(d)
if(x==null)x=$.c5()
w=E.ca(d)
if(w==null)w=$.c5()
u=new B.ac(new B.aj(v,v,new B.iz(C.p,C.p,new B.al(x.a.d,w.e,C.K,-1),C.p),v,v,v,v,C.V),C.cB,A.mY3(u),v)}else u=A.mY3(u)
return t.tz(u,this.b)},
$S:7}
A.kDI.prototype={
$1(d){return E.mhV(d,null,y.H)},
$S:z+11}
A.kDG.prototype={
$2(d,e){var x=this.a
return x.gfL().tm(new A.bQ2(x,e,new G.ax(e,y.O)),this.b)},
$S:92}
A.kDJ.prototype={
$1(d){var x,w,v,u,t,s,r,q,p,o=null,n=this.a,m=n.a.c,l=E.eiu(C.aE,o,B.d(new D.e(m.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o))
m=m.y===L.ex&&m.gjD().length!==0
x=n.a.c.b.b
w=B.d(new D.e(x).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
v=y.p
m=B.a([AF.pM(E.acp(C.aE,I.dtD,B.d(new D.e(x).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),N.Dt,w),!1,!1,!1,m)],v)
x=n.a.c
if(x.y===L.ex&&x.gj9().length!==0){x=B.d(new D.e(n.a.c.b.b).j("By project","\u062d\u0633\u0628 \u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u5225","Nach Projekt"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
v=B.a([],v)
for(w=y.R,u=0;u<3;++u){t=F.bn[u]
s=n.a.c
r=s.b.b
q=D.b_(t.b,r)
p=new D.e(r).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben")
s=s.gj9()
s=new D.e(r).dI(new B.aV(s,new A.kCW(t),B.aO(s).l("aV<1>")).gag(0))
r=n.c.q(w)
r=r==null?o:r.w.c
if(r==null)r=$.c5()
v.push(new E.CY(new B.O(q,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),new B.O(p,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),o,new B.O(s,o,r.b.b,o,o,o,o,o,o,o,o,o,o,o,o,o,o),o,new A.kCX(n,t),!1,o,o,o))}m.push(E.OT(v,x,o))}return A.aRO(B.i(m,C.k,o,C.b,C.j,24,C.c),o,l)},
$S:z+12}
A.kCW.prototype={
$1(d){return d.d===this.a.a},
$S:z+1}
A.kCX.prototype={
$0(){var x=this.a.a.c
new A.kCM(this.b).$1(x.c)
x.X()
return null},
$S:0}
A.kCM.prototype={
$1(d){d.a=L.Hc
d.d=B.ct([this.a.a],y.N)},
$S:z+0}
A.kCD.prototype={
$1(d){var x=this.a.a.c
new A.kBd(d).$1(x.c)
x.X()
return null},
$S:1}
A.kBd.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.kCE.prototype={
$0(){return this.a.a.c.pt()},
$S:0}
A.kCF.prototype={
$0(){var x=this.a.a.c
new A.kBc().$1(x.c)
x.X()
return null},
$S:0}
A.kBc.prototype={
$1(d){return d.a=L.fu},
$S:z+0}
A.kCG.prototype={
$0(){var x=this.a.a.c
new A.kBb(this.b).$1(x.c)
x.X()
return null},
$S:0}
A.kBb.prototype={
$1(d){var x=B.aT(d.d,y.N)
x.aA(0,this.a)
return d.d=x},
$S:z+0}
A.kCH.prototype={
$0(){var x=this.a.a.c
new A.kBa(this.b).$1(x.c)
x.X()
return null},
$S:0}
A.kBa.prototype={
$1(d){var x=B.aT(d.e,y.N)
x.aA(0,this.a)
return d.e=x},
$S:z+0}
A.kCJ.prototype={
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
w=B.d(q?new D.e(w.b.b).j("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck."):new D.e(w.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
u=B.a([],y.p)
if(q){q=A.nFY(p)
u.push(E.ka(B.d(new D.e(p.a.c.b.b).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),r,!1,r,q))}q=E.acp(u,r,w,N.Dt,x)}else{x=s.c
p=B.d(new D.e(x.a.c.b.b).oP(p),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
w=B.a([],y.p)
for(u=q.length,t=0;t<q.length;q.length===u||(0,B.H)(q),++t)w.push(A.nG1(x,q[t]))
q=E.OT(w,p,AU.aew)}return q},
$S:281}
A.kv3.prototype={
$1(d){return this.a.$0()},
$S:3}
A.kz_.prototype={
$0(){return A.mXZ(this.a)},
$S:0}
A.kAg.prototype={
$1(d){return d.lp()},
$S:z+0}
A.kAj.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mR(v.a):x.dE(v)},
$S:0}
A.kAk.prototype={
$0(){var x=this.a,w=this.b
return A.bhE(x,w,new A.kAi(x,w,this.c))},
$S:0}
A.kAi.prototype={
$0(){return this.a.a.c.j_(this.b,!this.c.y)},
$S:0}
A.kAl.prototype={
$0(){return A.mXP(this.a,this.b)},
$S:0}
A.kAm.prototype={
$1(d){return this.a.a.c.mR(this.b.a)},
$S:26}
A.kA3.prototype={
$0(){var x=this.a,w=x.a.c.pf(this.b),v=x.gfL(),u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.b)
if(v==null)v=u
u=x.a.c.b.b
E.maO(v,new D.e(u).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),new D.e(u).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),new A.kzU(x,w))},
$S:0}
A.kzU.prototype={
$0(){var x=this.a.a.c,w=x.a
w.po(this.b)
x.z=w.giV()
x.X()
return null},
$S:0}
A.kuZ.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+1}
A.kv_.prototype={
$1(d){return d.y},
$S:z+1}
A.kv0.prototype={
$0(){var x=this.a,w=this.b
return A.bhE(x,w,new A.kuT(x,w,this.c))},
$S:0}
A.kuT.prototype={
$0(){return this.a.a.c.j_(this.b,!this.c)},
$S:0}
A.kv1.prototype={
$0(){return A.e_N(this.a,this.b)},
$S:0}
A.kv2.prototype={
$0(){return A.mXP(this.a,this.b)},
$S:0}
A.kzC.prototype={
$0(){return this.a.a.c.oY(this.b,this.c)},
$S:0}
A.kuw.prototype={
$3(d,e,f){return new E.acj(e,Af.nA,this.a,N.b0C,null)},
$S:z+15}
A.kyN.prototype={
$0(){return A.kxp(this.a)},
$S:8}
A.kyk.prototype={
$1(d){var x=null,w=this.b
return E.cis(new A9.fg(new A.kyd(this.a,w),x),x,new A.kye(d),B.d(new D.e(w.a.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))},
$S:z+2}
A.kye.prototype={
$0(){return B.aD(this.a,!1).f6()},
$S:0}
A.kyd.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=this.b,n=new D.e(o.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status"),m=B.a([],y.f)
for(x=y.m,w=0;w<3;++w){v=L.jg[w]
u=new D.e(o.a.c.b.b)
m.push(new E.pV(v,new B.O([u.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),u.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),u.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][v.a],p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),x))}x=this.a
n=E.aRQ(p,m,n,new A.kxX(x,e),x.a,y.A)
m=new D.e(o.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
u=B.a([],y.n)
for(t=y.e,w=0;w<3;++w){v=L.jk[w]
s=new D.e(o.a.c.b.b)
u.push(new E.pV(v,new B.O([s.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),s.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),s.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][v.a],p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),t))}t=y.p
m=B.a([n,E.aRQ(p,u,m,new A.kxY(x,e),x.d,y.B)],t)
u=new D.e(o.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
s=B.a([],n)
for(w=0;w<3;++w)s.push(F.bn[w].a)
r=o.a.c
q=y.N
s=E.mhR(p,p,r.gl3(),u,new A.kxZ(x,e),s,p,x.b,q)
r=new D.e(r.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(w=0;w<5;++w)n.push(F.bX[w].a)
n=B.a([s,E.mhR(p,p,o.a.c.gl2(),r,new A.ky_(x,e),n,p,x.c,q)],t)
u=o.a.c.b.b
return B.i(B.a([new U.id(m,180,16,p),new U.id(n,180,16,p),H.bg(K.L,B.a([E.Ll(!1,B.d(new D.e(u).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,p,new A.ky1(x,o,d)),E.ka(B.d(new D.e(u).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,!1,p,new A.ky2(o,d))],t),K.au,C.x,K.L,8,12,p)],t),C.k,p,C.b,C.j,16,C.c)},
$S:128}
A.kxX.prototype={
$1(d){return this.b.$1(new A.kxF(this.a,d))},
$S:z+16}
A.kxF.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.kxY.prototype={
$1(d){return this.b.$1(new A.kxE(this.a,d))},
$S:z+17}
A.kxE.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.kxZ.prototype={
$1(d){return this.b.$1(new A.kxD(this.a,d))},
$S:19}
A.kxD.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.ky_.prototype={
$1(d){return this.b.$1(new A.kxC(this.a,d))},
$S:19}
A.kxC.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.ky1.prototype={
$0(){var x=this.b.a.c
new A.kxB(this.a).$1(x.c)
x.X()
B.aD(this.c,!1).aU(null)},
$S:0}
A.kxB.prototype={
$1(d){var x=this.a
d.a=x.a
d.d=x.b
d.e=x.c
d.b=x.d},
$S:z+0}
A.ky2.prototype={
$0(){A.mXZ(this.a)
B.aD(this.b,!1).aU(null)},
$S:0}
A.lqU.prototype={
$1(d){return new B.t(new B.E(0,480,0,B.a4(d,C.af,y.w).w.a.b*0.8),this.a.$1(d),null)},
$S:198}
A.kUf.prototype={
$0(){return new G.a6(new A.kU8(this.a,this.b),null)},
$S:z+5}
A.kU8.prototype={
$2(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=a0.b,i=A.mTw(d,j),h=this.a.a,g=this.b,f=y.p,e=B.a([],f)
for(x=0;x<2;++x){w=A5.eS[x]
v=new D.e(g.a.c.b.b)
e.push(new B.O([v.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),v.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][w.a],k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k))}u=E.mhZ(new A.kU5(g),h,e)
e=B.a([],f)
if(i){v=H.Q(u,1)
t=B.U(d,C.A)
t=t==null?k:t.gT()
e.push(H.C(B.a([v,new B.u(200+(t==null?C.w:t).a7(120),k,A.mYz(g),k)],f),C.h,k,C.b,C.j,32,k,k))}else e.push(B.i(B.a([u,A.mYz(g)],f),C.k,k,C.b,C.j,16,C.c))
switch(h){case 0:j=g.a.c
s=j.jc(j.Q)
j=g.a.c
r=j.b.e
q=AH.vT(j)
j=g.c
j.toString
j=B.U(j,C.A)
j=j==null?k:j.gT()
p=(j==null?C.w:j).a7(1)
j=g.c
j.toString
j=E.ca(j)
o=(j==null?$.c5():j).b
j=g.a.c.b.b
h=new D.e(j).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
v=new D.e(j).gnq()
n=E.mAM(k,h,k,q.b,k,new D.e(j).pO(s,r),168*C.i.H(p,1,1.6),q.a,v)
v=g.a.c.b.b
m=B.i(B.a([B.d(new D.e(v).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel").toUpperCase(),k,k,k,k,k,k,k,k,k,o.r,k,k,k,k,k),B.d(new D.e(v).b4(r),k,k,k,k,k,k,k,k,k,o.b,k,k,k,k,k),B.d(new D.e(g.a.c.b.b).ps(s,r),k,k,k,k,k,k,k,k,k,o.f,k,k,k,k,k)],f),C.v,k,C.b,C.j,4,C.c)
j=B.a([E.bmh(p>1.4?B.i(B.a([B.R(n,k,k),m],f),C.k,k,C.b,C.j,16,C.c):H.C(B.a([n,H.Q(m,1)],f),C.h,k,C.b,C.j,16,k,k),k,k,!1,k,k,k)],f)
if(s>0)j.push(g.aDH(g.a.c.Q))
h=A.mYB(g)
j.push(new B.a7(C.F,k,k,E.Ll(!1,B.d(new D.e(g.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),Aj.e3,k,h),k))
g=new A.baf(!1,B.i(j,C.k,k,C.b,C.j,16,C.c),A.nHL(g,i),k)
j=g
break
case 1:j=i?(j-32)/2:k
l=A.nDg(g)
if(j==null){j=B.a([new U.id(A.mWw(g),150,12,k),A.mWc(g)],f)
if(l!=null)j.push(l)
j.push(A.mVU(g,220))}else{h=B.aM(A.mWw(g),y.l)
if(l!=null)h.push(l)
j=B.a([new U.id(h,150,12,k),new A.baf(!1,A.mWc(g),A.mVU(g,Math.max(220,j*7/12-31)),k)],f)}j=B.i(j,C.k,k,C.b,C.j,24,C.c)
break
default:j=k}e.push(j)
return B.i(e,C.k,k,C.b,C.j,24,C.c)},
$S:16}
A.kU5.prototype={
$1(d){var x=this.a.a.c
x.w=A5.eS[d]
x.X()
return null},
$S:2}
A.kSP.prototype={
$0(){return this.a.a.c.k9(-1)},
$S:0}
A.kSQ.prototype={
$2(d,e){var x,w=null,v=this.a,u=v.a.c,t=u.b.b
u=u.Q
x=B.U(d,C.A)
x=x==null?w:x.gT()
u=new B.b5(B.a(new D.e(t).pw(u,e.b<(x==null?C.w:x).a7(320)).split(" \u2013 "),y.s),new A.kSO(),y.c_).aF(0," \u2013 ")
t=v.a.c
t=new D.e(t.b.b).qN(t.Q)
v=v.c
v.toString
v=E.ca(v)
return B.d(u,w,w,w,w,w,w,t,w,w,(v==null?$.c5():v).b.c,C.a1,w,w,w,w)},
$S:99}
A.kSO.prototype={
$1(d){return B.kp(d," ","\xa0")},
$S:12}
A.kSR.prototype={
$0(){return this.a.a.c.k9(1)},
$S:0}
A.kSI.prototype={
$1(d){var x=this.a.a.c
x.cx.a1(0,this.b,d)
x.X()
return null},
$S:118}
A.kSH.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:88}
A.kT9.prototype={
$0(){return A.kSV(this.a)},
$S:8}
A.kSX.prototype={
$1(d){var x=null,w=this.a.a.c,v=w.b.b,u=B.d(new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.cis(new A.bQv(w,x),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),new A.kSW(d),u)},
$S:z+2}
A.kSW.prototype={
$0(){B.aD(this.a,!1).aU(null)
return null},
$S:0}
A.kTJ.prototype={
$0(){var x=0,w=B.aq(y.H),v=this,u,t
var $async$$0=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:u=v.a
t=u.a.c.b.b
x=2
return B.ae(u.cl5(new D.e(t).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),new D.e(t).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),!0),$async$$0)
case 2:if(e===!0&&u.c!=null){u=u.a.c
u.f=!1
u.fm(F.bm)}return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.kTK.prototype={
$1(d){var x=this.a
new A.kTr(x,d).$0()
x.X()
return null},
$S:z+38}
A.kTr.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.kTL.prototype={
$1(d){var x=this.a
new A.kTq(x,d).$0()
x.X()
return null},
$S:9}
A.kTq.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.kTM.prototype={
$1(d){var x=this.a
new A.kTp(x,d).$0()
x.X()
return null},
$S:z+20}
A.kTp.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.kTO.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).b4(C.i.a4(d*60))},
$S:z+21}
A.kTP.prototype={
$1(d){var x=this.a
new A.kTo(x,d).$0()
x.X()
return null},
$S:9}
A.kTo.prototype={
$0(){return this.a.e=C.i.a4(this.b*60)},
$S:0}
A.ihu.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c,r=s.b.b,q=new D.e(r),p=t.gcn(),o=p.f?p.jB(q):C.dI,n=q.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),m=p.r?u:D.rk(p.a,p.b),l=B.T(2020,1,1,0,0,0,0),k=B.T(2040,12,31,0,0,0,0),j=y.p
j=B.a([E.mAL($.dz(),o.v(0,"start"),l,u,n,k,p.gq1(),m),E.OT(B.a([new A.c7V(q.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),p.c,q,new A.ih1(t),u)],j),u,u)],j)
x=o.v(0,"end")
if(x!=null)j.push(E.chR(u,x,u,u,u))
n=q.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
p=p.d
m=B.a([],y.M)
for(l=y.t,w=0;w<3;++w){v=F.bn[w]
m.push(new E.pV(v.a,new B.O(D.b_(v.b,r),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),l))}j.push(E.aRQ(o.v(0,"project"),m,n,new A.ih2(t),p,y.N))
r=q.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
p=q.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
j.push(E.Ls(u,!1,u,u,!0,o.v(0,"note"),u,u,u,u,p,u,u,u,r,4,2,!1,new A.ih4(t),u,u,u,u,u,u,u))
j.push(E.Ll(!1,B.d(q.j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,new A.ih5(t,s,d)))
return B.i(j,C.k,u,C.b,C.j,16,C.c)},
$S:85}
A.ih1.prototype={
$1(d){var x=this.a,w=x.gcn()
new A.igv(x,d).$0()
w.X()
return null},
$S:2}
A.igv.prototype={
$0(){return this.a.gcn().c=this.b},
$S:0}
A.ih2.prototype={
$1(d){var x=this.a,w=x.gcn()
new A.igt(x,d).$0()
w.X()
return null},
$S:1}
A.igt.prototype={
$0(){return this.a.gcn().d=this.b},
$S:0}
A.ih4.prototype={
$1(d){var x=this.a,w=x.gcn()
new A.igs(x,d).$0()
w.X()
return null},
$S:1}
A.igs.prototype={
$0(){return this.a.gcn().e=this.b},
$S:0}
A.ih5.prototype={
$0(){if(this.b.oW(this.a.gcn()))B.aD(this.c,!1).aU(!0)},
$S:0}
A.l3S.prototype={
$0(){return new G.a6(new A.l2V(this.a,this.b),null)},
$S:z+5}
A.l2V.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0=null,b1="\u060c ",b2=" \xb7 ",b3="Fieldwork Studio",b4=B.U(b5,C.A)
b4=b4==null?b0:b4.gT()
b4=b6.b/(b4==null?C.w:b4).a7(1)
x=b4>=540
w=this.a
v=w.a.c.go1()
u=$.dz()
t=B.T(B.am(u),B.aw(u),B.aF(u)+(1-B.b8(u)),0,0,0,0)
u=B.d(new D.e(w.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
s=y.p
r=B.a([],s)
for(q=y.O,p=this.b,o=p.a.c,n=y.x,m=0;m<5;++m){l=F.bX[m]
k=l.a
j=w.a.c
i=j.b.b
h=l.b
g=Aq.hX(new AQ.Fu(C.J,b0,32,b0,32,AR.f0,new E.V2(D.b_(h,i),b0,32,W.ed(b0,b0,new B.aK(o,n),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,X.aP,b0,b0),new G.ax("today-team-lead-"+k,q)),b0),1.15,0)
i=D.b_(h,i)
f=j.jA(k)
A:{if(f!=null){k=w.a.c.b.b
k=D.b_(f.b,k)
break A}k=new D.e(w.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}r.push(new E.CY(new B.O(i,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.O(k,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.a2(!0,g,b0),b0,b0,b0,!1,b0,b0,b0))}e=E.OT(r,u,b0)
u=B.d(new D.e(w.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
r=B.a([],s)
if(v.length===0){o=w.a.c.b.b
n=B.d(new D.e(o).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
r.push(E.BL(b0,b0,!1,b0,b0,B.d(new D.e(o).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),n,b0,b0))}for(o=v.length,m=0;n=v.length,m<n;v.length===o||(0,B.H)(v),++m)r.push(A.nIQ(w,v[m]))
o=w.a.c.b.b
k=B.d(new D.e(o).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
o=n===0?b0:new D.e(o).oo(new B.aV(v,new A.l2x(),B.aO(v).l("aV<1>")).gag(0),v.length)
o=o==null?b0:B.d(o,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
r.push(E.BL(Az.RU,new A.l2y(w),!1,b0,b0,o,k,b0,b0))
d=E.OT(r,u,Ay.jD)
u=w.a.c.b.b
r=new D.e(u).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
o=u===F.ao?b1:b2
u=B.d(r+o+new D.e(u).j(b3,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",b3),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
o=B.a([],s)
if(w.a.c.goq().length===0)o.push(E.BL(b0,b0,!1,b0,b0,b0,B.d(new D.e(w.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),b0,b0))
for(r=G.a0(w.a.c.goq(),0,y.a5),n=J.P(r.a),r=r.b,k=new G.a1(n,r);k.B();){j=k.c
j=j>=0?new B.w(r+j,n.gF()):B.M(B.X())
a0=j.b
i=new D.e(w.a.c.b.b).o0(a0)
h=w.a.c
g=h.b.b
a1=a0.a
a2=D.b_(a1[3],g)
g=g===F.ao?b1:b2
a1=h.ci(a1[4])
o.push(new E.CY(new B.O(i,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.O(a2+g+B.kp(a1," ","\xa0"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.bZ(Ac.jS,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,new G.ax("today-blocks-lead-"+j.a,q)),b0,b0,b0,!1,b0,b0,b0))}a3=E.OT(o,u,b0)
u=B.d(new D.e(w.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0)
r=B.a([],s)
if(w.a.c.gn6().length===0)r.push(E.BL(b0,b0,!1,b0,b0,b0,B.d(new D.e(w.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),b0,b0))
for(o=w.a.c.gn6(),n=o.length,m=0;m<o.length;o.length===n||(0,B.H)(o),++m){a4=o[m]
k=w.a.c
j=k.b.b
i=D.b_(a4.b,j)
h=new D.e(j).gcw()[B.b8(a4.f)-1]
j=j===F.ao?b1:b2
k=k.ci(a4.d)
r.push(new E.CY(new B.O(i,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.O(h+j+B.kp(k," ","\xa0"),b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0),new B.bZ(AA.pI,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,new G.ax("today-later-lead-"+a4.a,q)),b0,b0,new A.l2z(w,a4),!1,b0,b0,b0))}a5=E.OT(r,u,b0)
u=w.a.c.jG(F.ja)
a6=O.lz(new A.l2A(w),w.a.c.a.e.$0(),u,y.k)
u=new A.l3h()
a7=new G.cp(A.nJh(w),w.w)
a8=new G.cp(A.nJu(w,t),w.y)
a9=new G.cp(d,w.x)
r=w.a.c.b.b
q=$.dz()
o=new D.e(r).gcw()[B.b8(q)-1]
n=r===F.ao?b1:b2
p=p.b
q=B.d((o+n+new D.e(r).hP(q)).toUpperCase(),b0,b0,b0,b0,b0,b0,b0,b0,b0,p.r,b0,b0,b0,b0,b0)
w=new D.e(w.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
w=B.a([B.i(B.a([q,B.J(b0,b0,b0,B.d(w,b0,b0,b0,b0,b0,b0,b0,b0,b0,b4<260?p.b:p.a,b0,b0,b0,b0,b0),!1,b0,b0,b0,b0,b0,!1,b0,!1,b0,b0,!0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,b0,C.o,b0)],s),C.v,b0,C.b,C.j,4,C.c)],s)
if(x)w.push(new A.b9D(a7,a8,24,b0))
else C.d.D(w,B.a([a7,a8],s))
if(x)C.d.D(w,B.a([new A.b9D(a9,e,24,b0),H.C(B.a([H.Q(u.$1(B.a([a3,a5],s)),1),H.Q(a6,1)],s),C.v,b0,C.b,C.j,24,b0,b0)],s))
else C.d.D(w,B.a([a9,a3,e,a6,a5],s))
return u.$1(w)},
$S:10}
A.l2x.prototype={
$1(d){return d.y},
$S:z+1}
A.l2y.prototype={
$0(){return this.a.bJ(F.dg)},
$S:0}
A.l2z.prototype={
$0(){return this.a.dE(this.b)},
$S:0}
A.l2A.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=this.a,i=B.d(new D.e(j.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),h=B.a([],y.p)
if(J.fd(j.a.c.z.a[0]))h.push(E.BL(k,k,!1,k,k,k,B.d(new D.e(j.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,k))
for(x=G.a0(j.a.c.z.a[0],0,y.b0),w=J.P(x.a),x=x.b,v=new G.a1(w,x),u=e.b,t=y.O;v.B();){s=v.c
s=s>=0?new B.w(x+s,w.gF()):B.M(B.X())
r=s.b
q=r.a
switch(q[1].a){case 0:p=T.cM
break
case 1:p=A6.lc
break
case 2:p=AS.RN
break
case 3:p=Ac.jS
break
default:p=k}o=j.a.c
o=new D.e(o.b.b).lv(r,o.d6(q[3]))
n=j.a.c.b.b
m=D.b_(q[4],n)
l=n===F.ao?"\u060c ":" \xb7 "
q=q[0]
u.toString
q=new D.e(n).pp(q,u)
h.push(new E.CY(new B.O(o,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.O(m+l+B.kp(q," ","\xa0"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.bZ(p,k,k,k,k,k,k,k,k,k,k,k,k,new G.ax("today-feed-lead-"+s.a,t)),k,k,k,!1,k,k,k))}return E.OT(h,i,k)},
$S:z+22}
A.l3h.prototype={
$1(d){return B.i(d,C.k,null,C.b,C.j,20,C.c)},
$S:71}
A.kWZ.prototype={
$0(){var x=this.b
return this.a.a.c.j_(B.a([x.a],y.s),!x.y)},
$S:0}
A.kWY.prototype={
$3(d,e,f){var x,w,v,u,t=this,s=null,r=e.k(0,C.C),q=e.k(0,C.t),p=t.a,o=p.y,n=o!==r,m=B.d(t.b,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),l=t.c,k=l&&t.d!=null,j=t.e
k=k?B.i(B.a([B.d(j,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),t.d],y.p),C.v,s,C.b,C.j,4,C.c):B.d(j,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
l=l?s:t.d
j=W.ed(s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,X.aP,s,new B.aK(B.dp(s,s,s,s,o?C.kB:C.aK,s,s,s,s,s,s,s,s,s,s,s,s,!0,s,s,s,s,s,s,s,s),y.aP))
o=t.f
x=n?o.d:o.c
w=n?o.b:o.d
v=q||e.k(0,C.U)?A.mru(t.r,o):C.D
u=r?1:0
u=E.fw(s,o.d,s,s,s,s,x,C.D,w,s,s,s,v,s,s,C.l,u)
return E.BL(new E.mX(u,s,B.R(n?B.b2(T.cM,s,s,o.b,s,s,s,s,s,s,s,17,s,s):s,s,s),new G.ax("today-plan-lead-"+p.a,y.O)),s,!1,s,j,k,m,l,s)},
$S:z+23}
A.l_4.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+1}
A.l_9.prototype={
$0(){var x=0,w=B.aq(y.H),v=this,u,t,s
var $async$$0=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:t=v.a
s=t.c
s.toString
x=2
return B.ae(A.mtF(s,new A.l_h(v.b,t,v.c,v.d,v.e),y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.or(u)
t.z=s.giV()
t.X()}return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.l_h.prototype={
$1(d){var x,w,v,u,t,s=this,r=null,q=s.a,p=B.d(q,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),o=s.b,n=new D.e(o.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),m=B.a([],y.b8)
for(x=s.c,w=x.length,v=0;v<x.length;x.length===w||(0,B.H)(x),++v){u=x[v]
t=o.a.c
m.push(new A4.bY(D.b_(u.b,t.b.b),r,r,r,t.ci(u.d),C.ar,r,!0,u.a))}x=s.d
w=s.e
return E.cis(A4.r4(!0,m,r,new A.l_b(o,w),new A.l_c(x,o),r,new A.l_d(w),new A.l_e(x),r,360,r,new A.l_f(d),r,q),n,new A.l_g(d),p)},
$S:z+2}
A.l_g.prototype={
$0(){B.aD(this.a,!1).aU(null)
return null},
$S:0}
A.l_f.prototype={
$1(d){var x=d.x
x.toString
B.fC(x)
B.aD(this.a,!1).aU(x)
return null},
$S:z+24}
A.l_c.prototype={
$2(d,e){var x=null,w="Search tasks",v="\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645",u="Aufgaben durchsuchen",t=e.b,s=this.b,r=s.a.c.b.b
return new B.bx(new A.l_a(this.a,e,s),B.e7(E.Ls(x,!1,e.a,x,!0,x,x,t,x,x,new D.e(r).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,x,x,1,x,!1,x,e.c,x,Ad.jf,new D.e(r).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,x),C.n,x),t,x)},
$S:z+32}
A.l_a.prototype={
$2(d,e){var x=null,w=this.a.a,v=w.d,u=this.b.b.gbz()?A.mru(this.c,w):C.D
return new E.mX(E.fw(x,v,0,x,x,x,w.c,C.D,v,x,x,x,u,x,x,C.l,0),x,e,x)},
$S:z+26}
A.l_d.prototype={
$2(d,e){var x=null
return new B.n(I.ced,B.d(e.toUpperCase(),x,x,x,x,x,x,x,x,x,this.a.r,x,x,x,x,x),x)},
$S:103}
A.l_e.prototype={
$3(d,e,f){var x=null,w=f.k(0,C.t),v=B.d(e.a,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.b2(A6.lc,x,x,x,x,x,x,x,x,x,x,x,x,x),t=B.aT(f.e3(AC.x4),y.cD)
if(w)t.E(0,C.X)
return E.OV(!1,u,!1,v,t,w?W.ed(x,x,new B.aK(this.a.a.z,y.x),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,X.aP,x,x):x,x)},
$S:z+27}
A.l_b.prototype={
$1(d){var x=null
return new B.n(Ap.aW,B.d(new D.e(this.a.a.c.b.b).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),x,x,x,x,x,x,x,x,x,this.b.f,x,x,x,x,x),x)},
$S:27}
A.l_6.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u==null,s=w.b,r=s.a
if(t){u=r.c.b.b
r=w.c
r=r==null?C.ad:d.e3(r.a)
x=new D.e(u).oH(r)}else x=new D.e(r.c.b.b).b4(u.a[2])
u=s.a
u=t?new D.e(u.c.b.b).ph(x):new D.e(u.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt")+", "+x
t=t?C.T:s.c.q(y.I).w
return B.J(v,v,v,A_.cO(C.F,B.d(x,L.jE,v,v,v,v,v,v,v,v,w.d.a.wO(w.e,Ae.a5,48,1),v,t,v,v,v),Z.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v)},
$S:94}
A.l_5.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:75}
A.l_7.prototype={
$4$primary(d,e,f,g){var x=null,w=this.b,v=w.d
return A.mYO(this.a,d,e,f,new B.t(new B.E(0,1/0,48+v.b*v.c-2*w.e,1/0),B.R(new B.n(C.hr,new B.aH(new A.l_8(e,this.c),x),x),x,x),x),g)},
$S:764}
A.l_8.prototype={
$1(d){var x=null,w=d.q(y.D)
if(w==null)w=C.bl
return B.d(this.a,x,x,x,x,x,x,x,x,x,this.b.e.u(w.w.b),C.a1,x,x,x,x)},
$S:38}
A.kX3.prototype={
$3(d,e,f){var x,w,v,u,t,s,r=this,q=null,p=e.k(0,C.I),o=e.k(0,C.t),n=e.k(0,C.U),m=r.a&&!o
if(p){x=r.b
w=x.c
v=w
w=x
x=v}else{x=r.b
w=m?x.r:x.c
v=w
w=x
x=v}if(p)u=w.f
else u=m?w.w:w.d
t=p?w.f:w.d
if(p)w=C.D
else w=o?r.c:w.d
if(e.k(0,C.C))s=1
else s=n&&!o?0.5:0
return new E.mX(E.fw(q,t,q,q,q,q,x,C.D,u,q,q,q,w,q,q,C.l,s),q,r.d,q)},
$S:z+28}
A.l03.prototype={
$2(d,e){return d>e?d:e},
$S:37}
A.l05.prototype={
$4(d,e,f,g){var x=null,w=this.a,v=this.b
return A.mYO(w,"stat-"+d,e+", "+f,new A.l06(w,g),new B.n(AO.B1,B.i(B.a([B.d(e.toUpperCase(),x,x,x,x,x,x,x,x,x,v.r,x,x,x,x,x),A_.cO(C.F,B.d(f,x,x,x,x,x,x,x,!1,x,v.b,x,x,x,x,x),Z.aB)],y.p),C.k,x,C.cO,C.j,4,C.c),x),!1)},
$S:z+29}
A.l06.prototype={
$0(){return this.a.bJ(this.b)},
$S:0}
A.l04.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=null,a7="Open tasks",a8="\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629",a9="Offene Aufgaben",b0="Hours this week",b1="\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639",b2="Stunden diese Woche",b3=b6.b,b4=B.U(b5,C.A)
b4=b4==null?a6:b4.gT()
x=b3/(b4==null?C.w:b4).a7(1)<260
b4=y.p
w=B.a([],b4)
for(v=a5.a,u=y.k,t=G.a0(v,0,u),s=J.P(t.a),t=t.b,r=new G.a1(s,t),q=y.O,p=a5.f,o=p.r,n=a5.e,m=a5.b,l=a5.c,k=a5.d;r.B();){j=r.c
j=j>=0?new B.w(t+j,s.gF()):B.M(B.X())
i=j.a
h=j.b
j=m.a.c.b.b
g=new D.e(j).gcw()[B.b8(h)-1]
f=j===F.ao?"\u060c ":" \xb7 "
j=new D.e(j).b4(l[i])
e=l[i]
d=e===0
e=d?a6:e/k
a0=""+i
d=d?n.C(0.4):n
a1=l[i]===0?2:a6
a2=m.a
if(x){a2=a2.c.b.b
a2=(a2===F.ao?F.cq[B.b8(h)-1]:new D.e(a2).gcw()[B.b8(h)-1])[0]}else{a2=a2.c.b.b
a2=a2===F.ao?F.cq[B.b8(h)-1]:new D.e(a2).gcw()[B.b8(h)-1]}w.push(new H.bv(1,C.a9,new E.bmP(g+f+j,B.i(B.a([new H.bv(1,C.a9,new B.a7(Ag.bj,a6,a6,new AN.ua(0.72,e,C.J,new B.az(d,!0,new B.u(a6,a1,a6,a6),new G.ax("today-day-slot-"+a0,q)),a6),a6),a6),new B.da(C.J,a6,a6,new B.O(a2,a6,o.u(n),a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,new G.ax("today-day-label-"+a0,q)),a6)],b4),C.k,a6,C.b,C.j,4,C.c),a6),a6))}a3=H.C(w,C.h,a6,C.b,C.j,0,a6,a6)
w=B.a([new D.e(m.a.c.b.b).j("Hours logged","\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Stunden")],y.s)
for(v=G.a0(v,0,u),u=J.P(v.a),v=v.b,t=new G.a1(u,v);t.B();){s=t.c
s=s>=0?new B.w(v+s,u.gF()):B.M(B.X())
r=m.a.c.b.b
w.push(new D.e(r).gcw()[B.b8(s.b)-1]+" "+new D.e(r).b4(l[s.a]))}w=C.d.aF(w,", ")
a4=B.J(a6,a6,a6,E.bmh(new G.a6(new A.l02(k,m,p,a3),a6),a6,L.j3,!1,a6,AP.aue,a6),!1,a6,a6,a6,a6,a6,!0,a6,!1,a6,a6,a6,a6,a6,a6,a6,!0,a6,a6,a6,a6,a6,w,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,C.o,a6)
w=B.a([],b4)
v=B.U(b5,C.A)
v=v==null?a6:v.gT()
v=(v==null?C.w:v).a7(1)
u=a5.r
t=a5.w
s=m.a
if(b3/v<210){b3=s.c
v=b3.b.b
b3=u.$4("tasks",new D.e(v).j(a7,a8,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",a9),new D.e(v).dI(b3.gj9().length),F.dg)
m=m.a.c
v=m.b.b
w.push(B.i(B.a([b3,u.$4("hours",new D.e(v).j(b0,b1,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",b2),new D.e(v).b4(m.jc(t)),F.fz)],b4),C.k,a6,C.b,C.j,8,C.c))}else{b3=s.c
b4=b3.b.b
b3=u.$4("tasks",new D.e(b4).j(a7,a8,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",a9),new D.e(b4).dI(b3.gj9().length),F.dg)
m=m.a.c
b4=m.b.b
w.push(new A.b9D(b3,u.$4("hours",new D.e(b4).j(b0,b1,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",b2),new D.e(b4).b4(m.jc(t)),F.fz),8,a6))}if(b6.d<1/0)w.push(H.Q(a4,1))
else w.push(a4)
return B.i(w,C.k,a6,C.b,C.j,14,C.c)},
$S:16}
A.l02.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.b,t=u.a
if(v===0)v=new D.e(t.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst")
else{t=t.c.b.b
v=new D.e(t).j("Hours logged","\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Stunden").toUpperCase()+"\xa0\xb7\xa0"+new D.e(t).b4(0)+"\u2060\u2013\u2060"+new D.e(u.a.c.b.b).b4(v)}v=B.a([B.d(v,w,w,w,w,w,w,w,w,w,x.c.r,w,w,w,w,w)],y.p)
if(e.d<1/0)v.push(H.Q(x.d,1))
else{u=B.U(d,C.A)
u=u==null?w:u.gT()
v.push(new B.u(w,62+(u==null?C.w:u).a7(24),x.d,w))}return B.i(v,C.k,w,C.b,C.j,4,C.c)},
$S:16}
A.kck.prototype={
$1(d){return new E.a_W(d,null)},
$S:z+31}
A.kcf.prototype={
$1(d){var x=this,w=null,v=B.d(x.a,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return E.mhT(B.a([E.bmq(!1,!1,B.d(x.c,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),new A.kcd(d)),E.bmq(!0,x.e,B.d(x.d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),new A.kce(d))],y.p),w,v)},
$S:z+4}
A.kcd.prototype={
$0(){B.aD(this.a,!1).aU(!1)
return null},
$S:0}
A.kce.prototype={
$0(){B.aD(this.a,!1).aU(!0)
return null},
$S:0}
A.kcj.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.mhT(B.a([E.bmq(!1,!1,B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kcg(d)),E.bmq(!1,!0,B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kch(d)),E.bmq(!0,!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kci(d))],y.p),u,v)},
$S:z+4}
A.kcg.prototype={
$0(){B.aD(this.a,!1).aU(null)
return null},
$S:0}
A.kch.prototype={
$0(){B.aD(this.a,!1).aU(!1)
return null},
$S:0}
A.kci.prototype={
$0(){B.aD(this.a,!1).aU(!0)
return null},
$S:0}
A.kcn.prototype={
$1(d){var x,w,v,u,t,s,r=null,q=this.a,p=q.a.c.b.b,o=new D.e(p).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),n=new D.e(p).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
p=new D.e(p).j("No matching commands","\u0644\u0627 \u062a\u0648\u062c\u062f \u0623\u0648\u0627\u0645\u0631 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30b3\u30de\u30f3\u30c9\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Befehle")
x=B.a([],y.E)
for(w=0;w<4;++w){v=F.bN[w]
u=new D.e(q.a.c.b.b)
t=v.a
x.push(new E.Ew([u.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),u.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),u.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),u.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t],new A.kcl(q,v),new B.bZ(A2.Sf[t],r,r,r,r,r,r,r,r,r,r,r,r,r),r))}u=new D.e(q.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen")
t=B.b2(AK.qB,r,r,r,r,r,r,r,r,r,r,r,r,r)
x.push(new E.Ew(u,A.mYB(q),t,r))
x.push(new E.Ew(new D.e(q.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),q.giz(),B.b2(Ax.o8,r,r,r,r,r,r,r,r,r,r,r,r,r),r))
u=q.a.c
if(u.as!=null){u=new D.e(u.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
t=q.c
t.toString
s=A3.eP()
x.push(new E.Ew(u,q.giq(),r,An.iG(t,new B.cI(C.cZ,!A3.eP(),!1,!1,s,C.aO),!0)))}return B.J(r,r,r,new B.t(I.b6f,E.mAI(!0,x,p,n,new A.kcm(d),r),r),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,o,r,r,r,r,r,r,r,r,!0,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r)},
$S:313}
A.kcm.prototype={
$1(d){B.aD(this.a,!1).aU(d)
return null},
$S:z+33}
A.kcl.prototype={
$0(){return this.a.bJ(this.b)},
$S:0}
A.kcc.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o=null,n=this.a,m=n.a.c
if(!m.f){m=m.b.b
x=B.d(new D.e(m).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
return A.aRO(E.acp(B.a([E.Ll(!1,B.d(new D.e(m).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),o,o,new A.kc9(n))],y.p),o,o,N.bb7,x),o,o)}m=B.a([],y.cF)
for(x=G.a0(B.a([new B.w(n.w,M.aH),new B.w(n.x,M.bs),new B.w(n.y,M.bs),new B.w(n.z,M.aH)],y.U),0,y.b),w=J.P(x.a),x=x.b,v=new G.a1(w,x);v.B();){u=v.c
u=u>=0?new B.w(x+u,w.gF()):B.M(B.X())
t=u.a
s=u.b
u=n.a.c.b.b
m.push(new E.a_X(s.a,new D.e(u).gku()[t].a,new D.e(u).gku()[t].b,s.b))}x=n.a.c
w=x.CW
v=B.a([],y.v)
for(r=0;r<4;++r){u=F.bN[r].a
q=A2.Sf[u]
p=new D.e(n.a.c.b.b)
v.push(new E.V3(new B.bZ(q,o,o,o,o,o,o,o,o,o,o,o,o,o),new B.O([p.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),p.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),p.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u],o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)))}u=n.a.c
q=u.as
u=u.r.a
switch(u){case 0:p=A.nJN(n)
break
case 1:p=A.nGi(n)
break
case 2:p=A.nI2(n)
break
case 3:p=A.nHY(n)
break
default:p=o}return E.mB6(new A.cin(p,q==null,v,u,new A.kca(n),new G.a6(new A.kcb(),o),o),x.gq3(),w,m)},
$S:144}
A.kc9.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fm(F.bm)
return null},
$S:0}
A.kcb.prototype={
$2(d,e){var x,w=null,v=e.b<100,u=v?C.J:C.F
v=v?"S":"Stint"
x=E.ca(d)
return new B.n(A0.bH,new B.a7(u,w,w,B.J(w,w,w,B.d(v,w,w,w,w,w,w,w,w,w,(x==null?$.c5():x).b.c,w,w,w,w,w),!1,w,w,w,w,w,!0,w,!1,w,w,!0,w,w,w,w,w,w,w,w,w,w,"Stint",w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,w),w),w)},
$S:180}
A.kca.prototype={
$1(d){return this.a.bJ(F.bN[d])},
$S:2}
A.kco.prototype={
$3(d,e,f){return new D.e(this.a.a.c.b.b).b4(C.i.a4(d*60))},
$S:z+34}
A.hPe.prototype={
$2(d,e){var x,w,v,u,t=null
if(A.mTw(d,e.b)){x=this.a
return H.C(B.a([H.Q(x.d,1),H.Q(x.e,1)],y.p),C.v,t,C.b,C.j,32,t,t)}x=this.a
w=y.p
v=x.e
u=x.d
return B.i(x.c?B.a([v,u],w):B.a([u,v],w),C.k,t,C.b,C.j,24,C.c)},
$S:44}
A.hgp.prototype={
$2(d,e){var x,w,v,u,t,s=null,r=this.a,q=r.gvQ(),p=q.b
if(p.c)x=R.hA
else x=r.f?V.nO:R.wU
w=new A.hgB(r,p)
v=w.$1(C.ae)
u=w.$1(C.H)
t=s
switch(p.a.a){case 0:break
case 1:t=C.ae
break
case 2:t=C.H
break}return E.mAD(t,new A.hg3(r,p),u,!1,new A.c66(q,x,new A.hg4(r,p),r.e),new B.lu(p.b.b,s,s),I.dJ_,s,L.io,v,"Stint")},
$S:z+35}
A.hgB.prototype={
$1(d){var x=this.b,w=E.nc2(x.r,x.f,d)
if(x.c)return w.lu(R.hA)
if(this.a.f)return w.lu(V.nO)
return w},
$S:z+36}
A.hg4.prototype={
$1(d){var x=this.b
new A.hfX(this.a,x,d).$0()
x.X()
return null},
$S:z+37}
A.hfX.prototype={
$0(){var x=this.c
this.b.c=x.i(0,R.hA)
this.a.f=x.i(0,V.nO)},
$S:0}
A.hg3.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=null,p=this.b,o=B.a4(d,q,y.w).w,n=p.d
if(n==null){n=B.U(d,C.A)
n=n==null?q:n.gT()
if(n==null)n=C.w}else n=new B.c9(n)
n=o.pa(!0,n)
o=y.C
x=y.aI
w=B.ay(o,x)
for(v=[!1,!0],u=this.a,t=0;t<2;++t){s=v[t]
r=!s
w.D(0,B.c_([new B.cI(C.fd,r,!1,!1,s,C.aO),new A.hfK(u),new B.cI(C.cZ,r,!1,!1,s,C.aO),new A.hfL(u)],o,x))}return new O.hr(p,B.hq(new Au.hu(w,e,q),n),q)},
$S:z+25}
A.hfK.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.ig()},
$S:0}
A.hfL.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.hC()},
$S:0}
A.hWO.prototype={
$1(d){return d.ghL()===this.a.ghL()},
$S:418};(function installTearOffs(){var x=a._instance_0u
x(A.bQi.prototype,"gik","cj",3)
var w
x(w=A.bh4.prototype,"giq","hC",30)
x(w,"giz","eK",3)
x(w,"glm","ig",3)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.j,[A.chw,A.cin,A.des,A.c7V,A.b9D,A.baf])
x(B.db,[A.eiw,A.i9a,A.i9b,A.ib8,A.ib9,A.iba,A.i9D,A.i9E,A.ibb,A.ibc,A.ibe,A.ibf,A.ibg,A.ibh,A.kPH,A.kPE,A.kPC,A.kPD,A.jF6,A.kES,A.kER,A.kEr,A.kDL,A.kDK,A.kDI,A.kDJ,A.kCW,A.kCM,A.kCD,A.kBd,A.kBc,A.kBb,A.kBa,A.kv3,A.kAg,A.kAm,A.kuZ,A.kv_,A.kuw,A.kyk,A.kxX,A.kxY,A.kxZ,A.ky_,A.kxB,A.lqU,A.kU5,A.kSO,A.kSI,A.kSH,A.kSX,A.kTK,A.kTL,A.kTM,A.kTP,A.ih1,A.ih2,A.ih4,A.l2x,A.l3h,A.kWY,A.l_4,A.l_h,A.l_f,A.l_e,A.l_b,A.l_6,A.l_7,A.l_8,A.kX3,A.l05,A.kck,A.kcf,A.kcj,A.kcn,A.kcm,A.kca,A.kco,A.hgB,A.hg4,A.hWO])
x(B.k,[A.bQ2,A.bQv,A.c66,A.bHv])
x(B.m,[A.bQi,A.dfM,A.bh4,A.cVK])
x(B.dX,[A.i8G,A.i8H,A.idA,A.idf,A.ibj,A.ibi,A.kPG,A.kEe,A.kE1,A.kDG,A.kyd,A.kU8,A.kSQ,A.kTO,A.ihu,A.l2V,A.l2A,A.l_c,A.l_a,A.l_d,A.l_5,A.l03,A.l04,A.l02,A.kcc,A.kcb,A.hPe,A.hgp,A.hg3])
x(B.dR,[A.kPI,A.kPB,A.kPF,A.kCX,A.kCE,A.kCF,A.kCG,A.kCH,A.kCJ,A.kz_,A.kAj,A.kAk,A.kAi,A.kAl,A.kA3,A.kzU,A.kv0,A.kuT,A.kv1,A.kv2,A.kzC,A.kyN,A.kye,A.kxF,A.kxE,A.kxD,A.kxC,A.ky1,A.ky2,A.kUf,A.kSP,A.kSR,A.kT9,A.kSW,A.kTJ,A.kTr,A.kTq,A.kTp,A.kTo,A.igv,A.igt,A.igs,A.ih5,A.l3S,A.l2y,A.l2z,A.kWZ,A.l_9,A.l_g,A.l06,A.kcd,A.kce,A.kcg,A.kch,A.kci,A.kcl,A.kc9,A.hfX,A.hfK,A.hfL])
w(A.d9I,B.ea)
w(A.dVx,E.OU)})()
B.cy(b.typeUniverse,JSON.parse('{"chw":{"j":[],"b":[]},"cin":{"j":[],"b":[]},"bQ2":{"k":[],"b":[]},"bQv":{"k":[],"b":[]},"c66":{"k":[],"b":[]},"bh4":{"m":["c66"]},"bHv":{"k":[],"b":[]},"bQi":{"m":["bQ2"]},"des":{"j":[],"b":[]},"c7V":{"j":[],"b":[]},"dfM":{"m":["bQv"]},"b9D":{"j":[],"b":[]},"baf":{"j":[],"b":[]},"cVK":{"m":["bHv"]},"d9I":{"ea":["OU"],"ea.T":"OU"},"dVx":{"OU":[]}}'))
var y=(function rtii(){var x=B.L
return{h:x("eR"),g:x("Ew"),F:x("IQ<eR>"),X:x("IQ<ep>"),u:x("pV<qx>"),Y:x("pV<ek>"),t:x("pV<l>"),e:x("pV<en>"),m:x("pV<eo>"),J:x("pV<r>"),P:x("OY<l>"),j:x("Lu"),k:x("aX"),D:x("iW"),I:x("e3"),o:x("o<IP>"),E:x("o<Ew>"),v:x("o<V3>"),Q:x("o<Lm>"),V:x("o<BM>"),c:x("o<IQ<eR>>"),G:x("o<IQ<ep>>"),Z:x("o<pV<qx>>"),a:x("o<pV<ek>>"),M:x("o<pV<l>>"),n:x("o<pV<en>>"),f:x("o<pV<eo>>"),aZ:x("o<pV<r>>"),bO:x("o<BO>"),d:x("o<OY<l>>"),cR:x("o<OZ>"),_:x("o<Lr>"),cF:x("o<a_X>"),bJ:x("o<aX>"),b8:x("o<bY>"),T:x("o<dW>"),U:x("o<+(dP<m<k>>,jw)>"),q:x("o<+destructive,glyph,name,run(z,h,l,~())>"),s:x("o<l>"),aY:x("o<fo>"),p:x("o<b>"),cw:x("o<r>"),L:x("o<b7?>"),r:x("ak<fh>"),z:x("ak<m<k>>"),K:x("ak<bh4>"),c_:x("b5<l,l>"),w:x("eU"),W:x("ep"),by:x("qx"),b:x("+(dP<m<k>>,jw)"),b0:x("+at,kind,minutes,person,subject(aX,p8,x,l,+(l,l,l,l))"),a5:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),C:x("fZ"),aa:x("ek"),N:x("l"),ak:x("hA<OU>"),bA:x("pm"),B:x("en"),A:x("eo"),aF:x("lP<l>"),O:x("ax<l>"),l:x("b"),cD:x("V"),x:x("aK<f?>"),aP:x("aK<aC?>"),R:x("aNY"),y:x("z"),i:x("r"),S:x("x"),cM:x("a8?"),H:x("~"),aI:x("~()")}})();(function constants(){var x=a.makeConstList
I.b6f=new B.E(0,560,0,460)
I.bb_=new E.a_S(null,54,null)
I.a0y=new E.a_S(null,64,null)
I.dGi=x([I.bb_,I.a0y,I.a0y,I.a0y],y.p)
I.c3R=new B.cD(C.y,C.b,C.j,C.k,null,C.c,null,12,I.dGi,null)
I.ced=new B.K(12,16,12,4)
I.dtD=new B.bZ(A2.ayM,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.bcZ=new A.d9I()
I.dJ_=x([I.bcZ],B.L("o<ea<@>>"))
I.f1j=new B.aK(AB.cj,B.L("aK<fK?>"))
I.egj=new W.b7(null,null,null,null,null,null,null,null,null,I.f1j,null,null,null,null,null,null,null,null,null,null,null,null,null,X.aP)
I.f_r=new G.ax("task-column",y.O)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"ojI","nhe",()=>{var w,v,u,t,s=B.a([],B.L("o<oF>"))
for(w=$.mzu(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.x0(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["xxe1PCiIc8cepIqJRO8XidL2rZ4="]=a.current})($__dart_deferred_initializers__);