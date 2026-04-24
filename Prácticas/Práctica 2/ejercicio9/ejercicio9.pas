program ej9;
const
  valoralto = 9999;
type
  cliente = record
     codigo: integer;
     nombre: string;
	 apellido: string;
	 anio: integer;
	 mes: integer;
  end;
  
  venta = record
	 codigo: integer;
     nombre: string;
	 apellido: string;
     anio: integer;
	 mes: integer;
	 dia: integer;
     monto: real;
  end;
  
  maestro = file of venta;
  
procedure crearMaestro(var mae: maestro);
var
  txt: text;
  v: venta;
  nombre: string;
begin
  assign(txt, 'ventas.txt');
  reset(txt);
  write('Ingrese el nombre del archivo maestro: ');
  readln(nombre);
  assign(mae, nombre);
  rewrite(mae);
  while (not EOF(txt)) do begin
     with v do begin
        readln(txt, codigo, anio, mes, dia, monto, nombre);
        readln(txt, apellido);
        write(mae, v);
     end;
  end;
  writeln('Archivo binario maestro creado');
  close(txt);
  close(mae);
end;

procedure leer(var mae: maestro; var dato: venta);
begin
  if (not EOF(mae)) then
     read(mae, dato)
  else
     dato.codigo:= valoralto;
end;

procedure procesarMaestro(var mae: maestro);
var
  v: venta;
  c: cliente;
  totalMes, totalAnual, totalEmpresa: real;
begin
  reset(mae);
  leer(mae, v);
  totalEmpresa:= 0;
  while (v.codigo <> valoralto) do begin
     writeln('Codigo de cliente ', v.codigo, ' Nombre ', v.nombre, ' Apellido ', v.apellido);
     c.codigo:= v.codigo;
     while (v.codigo = c.codigo) do begin
	    writeln('Año ', v.anio);
	    c.anio:= v.anio;
		totalAnual:= 0;
        while (v.codigo = c.codigo) and (v.anio = c.anio) do begin
           c.mes:= v.mes;
		   totalMes:= 0;
		   while (v.codigo = c.codigo) and (v.anio = c.anio) and (v.mes = c.mes) do begin
		      totalMes:= totalMes + v.monto;
		      leer(mae, v);
		   end;
		   if (totalMes <> 0)then begin
			 writeln('Total gastado en el mes ', c.mes, ' : $ ', totalMes:0:2);
			 totalAnual := totalAnual + totalMes;
		   end;
		end;
		writeln('Total gastado en el año: $', totalAnual:0:2); 
		writeln('----------------------------');
		totalEmpresa := totalEmpresa + totalAnual;
	 end;
  end;
  writeln('Monto total de ventas obtenido por la empresa: $', totalEmpresa:0:2);
  close(mae);
end;

var
  mae: maestro;
begin
  crearMaestro(mae);
  procesarMaestro(mae);
end.
