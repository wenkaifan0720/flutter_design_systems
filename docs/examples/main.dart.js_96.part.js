((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,H,G,I,F,E,A={
kT2(d,e,f){var x=d.a,w=x[0],v=e.a,u=v[0],t=x[1],s=v[1],r=x[2],q=v[2]
x=x[3]
return new B.dA([w+(u-w)*f,t+(s-t)*f,r+(q-r)*f,x+(v[3]-x)*f])},
lx9(d,e,f){var x
A:{if(D.bF===d||D.mA===d){x=e-f
break A}if(D.qk===d){x=e-0.5857864376269049*f
break A}if(D.a5G===d||D.a5H===d){x=e
break A}if(D.a5I===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
kr8(d,e){var x,w=B.m9(d,e,0.3333333333333333)
w.toString
x=B.m9(d,e,0.6666666666666666)
x.toString
return new B.dA([d,w,x,e])},
kQv(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
for(x=0;x<f;){w=x*n
v=d.$1(w)
u=d.$1(w)
w=e.$1(w)
t=w.a
w=w.b
s=u.a
u=u.b;++x
r=x*n
q=d.$1(r)
p=e.$1(r)
o=p.a
p=p.b
l.push(new B.dA([v,new B.t(s+t*m,u+w*m),new B.t(q.a-o*m,q.b-p*m),d.$1(r)]))}return l},
kqz(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.kQv(new A.jwh(),new A.jwi(),2)
case 5:return A.kQv(new A.jwj(),new A.jwk(),2)
case 1:return D.dsu
case 2:return B.a([A.kr8(C.kv,C.dl)],y.e)
case 3:return B.a([A.kr8(C.kv,G.wz),A.kr8(G.wz,C.dl)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.i.d8(x)))
v=new A.jwl()
u=B.a([C.kv],y.g)
for(t=1;t<=x;++t){s=t/x
r=v.$2(s,f)
u.push(new B.t(v.$2(1-(t-1)/x,e),r))
u.push(new B.t(v.$2(1-s,e),r))}x=B.a([],y.e)
for(q=0;q<u.length-1;){s=u[q];++q
p=u[q]
o=B.m9(s,p,0.3333333333333333)
o.toString
n=B.m9(s,p,0.6666666666666666)
n.toString
x.push(new B.dA([s,o,n,p]))}return x}},
lCO(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.aP(d,y.S)
for(x=y.e;f.length<8;){for(w=0,v=-1,u=0;u<f.length;++u){t=f[u].a
s=t[3]
t=t[0]
r=s.a-t.a
t=s.b-t.b
q=Math.sqrt(r*r+t*t)
if(q>v+1e-9){v=q
w=u}}t=f[w].a
p=t[0]
o=t[1]
n=t[2]
m=t[3]
t=o.a
s=o.b
r=(p.a+t)/2
l=(p.b+s)/2
k=n.a
j=n.b
t=(t+k)/2
s=(s+j)/2
k=(k+m.a)/2
j=(j+m.b)/2
i=(r+t)/2
h=(l+s)/2
t=(t+k)/2
s=(s+j)/2
g=new B.t((i+t)/2,(h+s)/2)
C.e.lv(f,w)
C.e.Xr(f,w,B.a([new B.dA([p,new B.t(r,l),new B.t(i,h),g]),new B.dA([g,new B.t(t,s),new B.t(k,j),m])],x))}return f},
kTk(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=B.ej(8,D.e42,!1,y.S)
for(x=y.e,w=J.cz(d),v=0;v<6;++v){u=D.OZ[v]
t=w.t(d,u.a)
if(t===0)continue
s=A.lCO(A.kqz(u,e,f))
r=B.a([],x)
for(q=0;q<8;++q){p=h[q].a
o=p[0]
n=s[q].a
m=n[0]
l=p[1]
k=n[1]
j=p[2]
i=n[2]
p=p[3]
n=n[3]
r.push(new B.dA([new B.t(o.a+m.a*t,o.b+m.b*t),new B.t(l.a+k.a*t,l.b+k.b*t),new B.t(j.a+i.a*t,j.b+i.b*t),new B.t(p.a+n.a*t,p.b+n.b*t)]))}h=r}return h},
jzh(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.OZ[x]===d?1:0)
return w},
kr7(d,e,f){var x,w,v,u=B.a([],y.n)
for(x=J.cz(d),w=J.cz(e),v=0;v<x.gag(d);++v)u.push(x.t(d,v)+(w.t(e,v)-x.t(d,v))*f)
return u},
a09(d){var x,w,v
for(x=J.cz(d),w=0,v=1;v<x.gag(d);++v)if(x.t(d,v)>x.t(d,w))w=v
return D.OZ[w]},
dwn(d){var x,w,v,u=A.a09(d).a
for(x=J.cz(d),w=0;w<x.gag(d);++w){v=x.t(d,w)
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
pc(d,e,f,g,h){var x=null
return new A.k7(h,x,d,f,e?D.aOo:D.zn,x,x,x,0,g)},
J_(d){var x,w,v,u=null
A:{if(d instanceof A.k7){x=d
break A}if(d instanceof B.cd){w=d.a
v=d.b
x=A.pc(v,!1,u,w,D.bF)
break A}if(d instanceof I.nY){w=d.a
v=d.b
x=A.pc(v,!1,u,w,D.mA)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.pc(v,!1,u,w,D.qk)
break A}if(d instanceof B.jm){w=d.a
x=A.pc(C.bo,!0,u,w,D.bF)
break A}x=u
break A}return x},
kIg(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.kr7(d.ga5F(),e.ga5F(),f)
if(d.gajT()||e.gajT()){if(f===0)return d
if(f===1)return e
w=B.a([],y.b)
for(v=0;v<4;++v)w.push(A.kr7(d.ap2(v),e.ap2(v),f))
u=C.e.cP(w,new A.eEE())
t=B.ew(d.a,e.a,f)
s=A.a09(x)
r=A.a09(w[0])
q=A.a09(w[1])
p=A.a09(w[2])
o=A.a09(w[3])
n=B.nN(d.d,e.d,f)
n.toString
m=A.kT2(d.f,e.f,f)
l=d.e
if(l!=null&&e.e!=null)l=B.b5(l,e.e,f)
else l=f<0.5?l:e.e
k=A.dwn(x)
if(u)w=null
j=B.mJ(d.x,e.x,f)
i=B.b5(d.y,e.y,f)
i.toString
return new A.k7(s,new A.cgv(r,q,p,o),n,l,m,k,w,j,i,t)}w=B.ew(d.a,e.a,f)
t=A.a09(x)
s=B.nN(d.d,e.d,f)
s.toString
r=A.kT2(d.f,e.f,f)
q=d.e
if(q!=null&&e.e!=null)q=B.b5(q,e.e,f)
else q=f<0.5?q:e.e
p=A.dwn(x)
o=B.mJ(d.x,e.x,f)
n=B.b5(d.y,e.y,f)
n.toString
return new A.k7(t,null,s,q,r,p,null,o,n,w)},
lie(d,e){var x
if(d==null||e==null)return d==null?e==null:d===e
for(x=0;x<4;++x)if(!B.bK(d[x],e[x]))return!1
return!0},
Gg:function Gg(d,e){this.a=d
this.b=e},
jwh:function jwh(){},
jwi:function jwi(){},
jwj:function jwj(){},
jwk:function jwk(){},
jwl:function jwl(){},
cgv:function cgv(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
eEN:function eEN(){},
k7:function k7(d,e,f,g,h,i,j,k,l,m){var _=this
_.b=d
_.c=e
_.d=f
_.e=g
_.f=h
_.r=i
_.w=j
_.x=k
_.y=l
_.a=m},
eEJ:function eEJ(){},
eEE:function eEE(){},
eEI:function eEI(){},
eEF:function eEF(d,e){this.a=d
this.b=e},
eEH:function eEH(d,e,f){this.a=d
this.b=e
this.c=f},
eEG:function eEG(d,e){this.a=d
this.b=e},
eED:function eED(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
eEK:function eEK(){},
jj:function jj(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
eEL:function eEL(d){this.a=d},
eEM:function eEM(){},
d1F:function d1F(){},
d1G:function d1G(){}},D
J=c[1]
B=c[0]
C=c[2]
H=c[315]
G=c[787]
I=c[313]
F=c[327]
E=c[321]
A=a.updateHolder(c[291],A)
D=c[618]
A.Gg.prototype={
a7(){return"RawCornerStyle."+this.b}}
A.cgv.prototype={
gam5(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.m)},
gaZ(d){return C.e.cP(this.gam5(),new A.eEN())},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.cgv&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d
else x=!0
return x},
ga2(d){var x=this
return B.aE(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
kJ(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.B("topStart",t.a),new B.B("topEnd",t.b),new B.B("bottomStart",t.c),new B.B("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCornerStyles("+C.e.aT(s,", ")+")"},
I(d){return this.kJ()}}
A.k7.prototype={
gxB(){var x=this.f.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
ga5F(){var x=this.r
return x==null?A.jzh(this.b):x},
gajT(){if(this.w==null){var x=this.c
x=x==null?null:x.gaZ(0)
x=x===!1}else x=!0
return x},
ap2(d){var x,w,v=this.w
if(v!=null)return v[d]
x=this.c
w=x==null?null:x.gam5()[d]
if(w!=null)return A.jzh(w)
return this.ga5F()},
ga3H(){var x=this,w=!1
if(x.r==null)if(x.w==null)if(x.b===D.bF){w=x.c
w=w==null?null:C.e.cP(w.gam5(),new A.eEJ())
w=w!==!1}return w},
atn(d,e){var x=this,w=x.x
return new A.k7(x.b,x.c,x.d,x.e,x.f,x.r,x.w,(w==null?C.F:w).D(0,d),Math.max(x.y,e),x.a)},
pg(d){return this.atn(d,0)},
gey(){var x=this.a.gha()
return new B.L(x,x,x,x)},
a9(d){var x,w=this,v=w.a.a9(d),u=w.d.bd(0,d),t=w.e
t=t==null?null:t*d
x=w.x
if(x==null)x=null
else x=x.bd(0,d)
return new A.k7(w.b,w.c,u,t,w.f,w.r,w.w,x,w.y*d,v)},
a72(d,e,f,g,h){var x,w=this,v=g==null?w.a:g,u=d==null?w.d:d
if(e==null)x=w.f
else x=D.zn
return new A.k7(w.b,w.c,u,w.e,x,w.r,w.w,w.x,w.y,v)},
aS(d){var x=null
return this.a72(x,x,x,d,x)},
im(d){var x=null
return this.a72(d,x,x,x,x)},
aqW(d,e){return this.a72(d,e,null,null,null)},
iT(d,e){var x=A.J_(d)
if(x!=null)return A.kIg(x,this,e)
return this.pV(d,e)},
iZ(d,e){var x=A.J_(d)
if(x!=null)return A.kIg(this,x,e)
return this.pW(d,e)},
aS5(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=d.d.Y(a4),a1=d.x,a2=a1==null?null:a1.Y(a4)
if(a2==null)a2=C.F
x=a3.aU(-a5)
w=new A.eEI()
v=new A.eEG(new A.eEF(d,w),new A.eEH(d,Math.max(x.gbv()/2,0),w))
a1=d.f.a
u=a1[0]
t=a1[1]
s=a1[2]
r=a1[3]
q=a4===C.I
a1=y.n
p=q?B.a([t,u,s,r],a1):B.a([u,t,r,s],a1)
if(d.gajT()){a1=y.b
o=B.a([],a1)
for(n=0;n<4;++n)o.push(d.ap2(n))
m=q?B.a([o[1],o[0],o[2],o[3]],a1):B.a([o[0],o[1],o[3],o[2]],a1)}else m=null
l=m==null?B.ej(4,d.ga5F(),!1,y.H):m
k=a2.a+a5
j=a2.c+a5
i=a2.b+a5
h=a2.d+a5
g=[v.$5(a0.a,k,i,p[0],l[0]),v.$5(a0.b,j,i,p[1],l[1]),v.$5(a0.d,j,h,p[2],l[2]),v.$5(a0.c,k,h,p[3],l[3])]
a1=g[0].pw(0,C.ai)
o=g[1].pw(0,C.ai)
f=g[2].pw(0,C.ai)
e=B.qc(x,g[3].pw(0,C.ai),f,a1,o).DO()
return new B.bx(x,B.a([new B.aA(e.e,e.f),new B.aA(e.r,e.w),new B.aA(e.x,e.y),new B.aA(e.z,e.Q)],y.K),m)},
TY(d,e,f){var x=this.aS5(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.qc(x.a,w[3],t,v,u)},
bWa(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=a3.a,d=a3.b,a0=a3.c,a1=a3.d,a2=B.a([new B.t(e,d),new B.t(a0,d),new B.t(a0,a1),new B.t(e,a1)],y.g)
a1=$.H()
e=B.a([],y.v)
x=new B.aq(a1.r,C.T,null,null,e)
for(d=a5==null,w=this.r,a0=w==null,a1=this.b,v=0;v<4;++v){u=(v&1)===1
if(u){t=a4[v]
s=t.a}else{t=a4[v]
s=t.b}r=u?t.b:t.a
q=new A.eED(a2,v,s,r)
p=q.$1(C.kv)
u=p.a
t=p.b
if(v===0){u=new B.bN(u,t)
e.push(u)
t=x.f
if(t!=null)u.bF(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}else{u=new B.aD(u,t)
e.push(u)
t=x.f
if(t!=null)u.bF(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}if(d)o=a0?A.kqz(a1,s,r):A.kTk(w,s,r)
else{n=a5[v]
o=A.dwn(n)==null?A.kqz(A.a09(n),s,r):A.kTk(n,s,r)}for(u=o.length,m=0;m<o.length;o.length===u||(0,B.K)(o),++m){t=o[m].a
l=t[1]
k=t[2]
j=t[3]
i=q.$1(l)
h=q.$1(k)
g=q.$1(j)
t=new B.qC(i.a,i.b,h.a,h.b,g.a,g.b)
e.push(t)
f=x.f
if(f!=null)t.bF(f)
t=x.e
if(t!=null)t.a.delete()
x.e=null}}x.T(new B.dL())
return x},
x5(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.ga3H()){x=new B.aq($.H().r,C.T,null,null,B.a([],y.v))
x.T(new B.fe(p.TY(d,e,f)))
return x}x=$.l2r()
B.iL(p)
w=x.a.get(p)
if(w==null){w=B.ap(y.z,y.i)
x.Z(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.bx(new B.A(v,t),e,f)
r=w.t(0,s)
if(r==null){if(w.gag(w)>=8)w.bS(0)
q=p.aS5(new B.F(0,0,0+v,0+t),e,f)
r=p.bWa(q.a,q.b,q.c)
w.Z(0,s,r)}return r.cn(new B.t(x,u))},
ca(d,e){return this.x5(d,e,0)},
hq(d){return this.ca(d,null)},
h8(d,e){return this.x5(d,e,this.a.gha())},
mF(d){return this.h8(d,null)},
gnd(){return!0},
l1(d,e,f,g){if(this.ga3H())d.cM(this.TY(e,g,0),f)
else d.ai(this.x5(e,g,0),f)},
rB(d,e,f){return this.l1(d,e,f,null)},
eX(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.aR)return
x=t.b
if(x===0){if(u.ga3H())d.cM(u.TY(e,f,0),t.jS())
else d.ai(u.x5(e,f,0),t.jS())
return}if(u.ga3H()){x=u.TY(e,f,-t.grS())
w=u.TY(e,f,t.gha())
$.H()
v=B.J()
v.r=t.a.gu()
d.v6(x,w,v)
return}d.ai(u.x5(e,f,-(x*t.d)/2),t.jS())},
U(d,e){return this.eX(d,e,null)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.k7&&e.a.i(0,x.a)&&e.b===x.b&&J.y(e.c,x.c)&&e.d.i(0,x.d)&&e.f.i(0,x.f)&&e.e==x.e&&B.bK(e.r,x.r)&&A.lie(e.w,x.w)&&J.y(e.x,x.x)&&e.y===x.y},
ga2(d){var x,w=this,v=w.r
if(v==null)v=null
else v=B.cC(v)
x=w.w
if(x==null)x=null
else x=B.cC(new B.nS(x,new A.eEK(),B.aJ(x).k("nS<1,Z?>")))
return B.aE(w.a,w.b,w.c,w.d,w.f,w.e,v,x,w.x,w.y,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
I(d){var x,w,v,u=this,t=u.f.a,s=t[0],r=t[1],q=t[2],p=t[3]
t=B.a([],y.s)
if(s>=1)t.push("topStart")
if(r>=1)t.push("topEnd")
if(q>=1)t.push("bottomStart")
if(p>=1)t.push("bottomEnd")
if(u.gxB())x="full"
else{w=u.d
x=t.length===0?w.I(0):w.I(0)+", full at "+C.e.aT(t,", ")}t=u.c
v=t==null||t.gaZ(0)?"":" "+t.kJ()+","
return"RawCornerBorder("+u.b.b+","+v+" "+x+", "+u.a.I(0)+")"}}
A.jj.prototype={
hz(d){var x,w=this
switch(d.a){case 0:x=0
break
case 1:x=w.b
break
case 2:x=w.c
break
case 3:x=w.d
break
case 4:x=w.e
break
case 5:x=w.f
break
case 6:x=1/0
break
default:x=null}return x},
aYJ(d,e){var x,w,v,u=this,t=null,s=d===E.b2
if(s||d===E.aT)x=C.bo
else{x=u.hz(d)
x=B.eR(new B.aA(x,x))}w=s?D.aOo:D.zn
v=s?u.r:t
return new A.k7(u.a,t,x,v,w,u.w,t,t,0,e)},
Cq(d){return this.aYJ(d,C.p)},
apM(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=null,i=d.a
if(i==null)i=E.aT
x=d.b
if(x==null)x=E.aT
w=d.c
if(w==null)w=E.aT
v=d.d
if(v==null)v=E.aT
if(i===x&&x===w&&w===v)return k.aYJ(i,e)
u=new A.eEL(k)
t=new A.eEM()
s=C.e.l(B.a([i,x,w,v],y.U),E.b2)
r=u.$1(i)
q=u.$1(x)
p=u.$1(w)
u=u.$1(v)
o=t.$1(i)
n=t.$1(x)
m=t.$1(w)
t=t.$1(v)
l=s?k.r:j
return new A.k7(k.a,j,new H.hQ(r,q,p,u),l,new B.dA([o,n,m,t]),k.w,j,j,0,e)},
nz(d){return this.apM(d,C.p)},
po(d){var x=this,w=x.r
w=w==null?null:w*d
return new A.jj(x.a,x.b*d,x.c*d,x.d*d,x.e*d,x.f*d,w,x.w)},
FF(d,e,f,g,h,i){var x=this,w=i==null,v=w?x.a:i,u=e==null?x.b:e,t=h==null?x.c:h,s=g==null?x.d:g,r=f==null?x.e:f,q=d==null?x.f:d
w=w?x.w:null
return new A.jj(v,u,t,s,r,q,x.r,w)},
aZM(d){var x=null
return this.FF(x,d,x,x,x,x)},
aZX(d){var x=null
return this.FF(x,x,x,x,d,x)},
aZT(d){var x=null
return this.FF(x,x,x,d,x,x)},
aZR(d){var x=null
return this.FF(x,x,d,x,x,x)},
aZL(d){var x=null
return this.FF(d,x,x,x,x,x)},
aZZ(d){var x=null
return this.FF(x,x,x,x,x,d)},
a75(d,e,f,g,h){return this.FF(d,e,f,g,h,null)},
Wb(d,e,f,g){return this.FF(null,d,e,f,g,null)},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.jj&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d&&e.e===w.e&&e.f===w.f&&e.r==w.r&&B.bK(e.w,w.w)
else x=!0
return x},
ga2(d){var x=this,w=x.w
if(w==null)w=null
else w=B.cC(w)
return B.aE(x.a,x.b,x.c,x.d,x.e,x.f,x.r,w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.d1F.prototype={}
A.d1G.prototype={}
var z=a.updateTypes(["z(Gg?)","aA(jE)","q(jE)"])
A.jwh.prototype={
$1(d){return new B.t(1-Math.sin(d),1-Math.cos(d))},
$S:232}
A.jwi.prototype={
$1(d){return new B.t(-Math.cos(d),Math.sin(d))},
$S:232}
A.jwj.prototype={
$1(d){return new B.t(Math.cos(d),Math.sin(d))},
$S:232}
A.jwk.prototype={
$1(d){return new B.t(-Math.sin(d),Math.cos(d))},
$S:232}
A.jwl.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.i.cB(e*d)/e},
$S:11}
A.eEN.prototype={
$1(d){return d==null},
$S:z+0}
A.eEJ.prototype={
$1(d){return d==null||d===D.bF},
$S:z+0}
A.eEE.prototype={
$1(d){return A.dwn(d)==null},
$S:1437}
A.eEI.prototype={
$3(d,e,f){var x,w,v,u,t
for(x=J.cz(d),w=0,v=0;v<6;++v){u=D.OZ[v]
t=x.t(d,u.a)
if(t!==0)w+=t*A.lx9(u,e,f)}return w},
$S:492}
A.eEF.prototype={
$3(d,e,f){if(e<=0)return 0
return Math.max(Math.max(this.b.$3(d,e,f),Math.min(e,this.a.y)),0)},
$S:492}
A.eEH.prototype={
$2(d,e){var x=this.a.e,w=this.b
return x==null?w:Math.min(w,Math.max(B.eL(this.c.$3(d,x,e)),0))},
$S:1439}
A.eEG.prototype={
$5(d,e,f,g,h){var x=this.a,w=new B.aA(x.$3(h,d.a,e),x.$3(h,d.b,f))
g=C.i.K(g,0,1)
if(g===0)return w
x=this.b
x=B.am1(w,new B.aA(x.$2(h,e),x.$2(h,f)),g)
x.toString
return x},
$S:1440}
A.eED.prototype={
$1(d){var x=this,w=x.b
return x.a[w].aN(0,D.dy7[w].bd(0,d.a*x.c)).aN(0,D.dnz[w].bd(0,d.b*x.d))},
$S:263}
A.eEK.prototype={
$1(d){return d},
$S:619}
A.eEL.prototype={
$1(d){var x
if(d===E.aT||d===E.b2)x=C.ai
else{x=this.a.hz(d)
x=new B.aA(x,x)}return x},
$S:z+1}
A.eEM.prototype={
$1(d){return d===E.b2?1:0},
$S:z+2};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.Gg,B.f3)
v(B.cV,[A.jwh,A.jwi,A.jwj,A.jwk,A.eEN,A.eEJ,A.eEE,A.eEI,A.eEF,A.eEG,A.eED,A.eEK,A.eEL,A.eEM])
v(B.dx,[A.jwl,A.eEH])
v(B.Z,[A.d1G,A.d1F])
w(A.cgv,A.d1G)
w(A.k7,B.cx)
w(A.jj,A.d1F)
x(A.d1F,B.bi)
x(A.d1G,B.bi)})()
B.cr(b.typeUniverse,JSON.parse('{"k7":{"cx":[],"e4":[]}}'))
var y=(function rtii(){var x=B.I
return{_:x("ny"),b:x("p<U<q>>"),g:x("p<t>"),v:x("p<e7>"),K:x("p<aA>"),U:x("p<jE>"),e:x("p<+(t,t,t,t)>"),s:x("p<n>"),n:x("p<q>"),m:x("p<Gg?>"),H:x("U<q>"),i:x("iZ"),z:x("+(A,kQ?,q)"),S:x("+(t,t,t,t)")}})();(function constants(){var x=a.makeConstList
D.qk=new A.Gg(2,"bevel")
D.bF=new A.Gg(0,"round")
D.zn=new B.dA([0,0,0,0])
D.dnz=x([C.kv,C.dl,F.Hl,F.mx],y.g)
D.mA=new A.Gg(1,"continuous")
D.a5G=new A.Gg(3,"notch")
D.a5H=new A.Gg(4,"step")
D.a5I=new A.Gg(5,"concave")
D.OZ=x([D.bF,D.mA,D.qk,D.a5G,D.a5H,D.a5I],B.I("p<Gg>"))
D.dOZ=new B.t(0.72,0)
D.dPn=new B.t(0.44,0)
D.aIC=new B.t(0.22,0.22)
D.e3X=new B.dA([C.kv,D.dOZ,D.dPn,D.aIC])
D.dO7=new B.t(0,0.44)
D.dOq=new B.t(0,0.72)
D.e3Y=new B.dA([D.aIC,D.dO7,D.dOq,C.dl])
D.dsu=x([D.e3X,D.e3Y],y.e)
D.dy7=x([C.dl,F.Hl,F.mx,C.kv],y.g)
D.qj=new A.jj(D.bF,4,8,12,16,28,null,null)
D.aOo=new B.dA([1,1,1,1])
D.e42=new B.dA([C.O,C.O,C.O,C.O])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"lXK","l2r",()=>B.kG("RawCornerBorder paths",B.I("fA<+(A,kQ?,q),iZ>")))})()};
(a=>{a["dk1Kt6p60NT7zGCoaaL7KpAKY54="]=a.current})($__dart_deferred_initializers__);