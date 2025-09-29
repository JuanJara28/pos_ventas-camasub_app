import styled from "styled-components";
import { GiAnchor } from "react-icons/gi";
export function Footer() {
  return (
    <Container>
      <section className="lock">
        <GiAnchor />
        <span>
          Cámara de Suboficiales • Escuela Naval de Suboficiales ARC Barranquilla
        </span>
      </section>
      <section className="derechos">
        <span>Servicio • Honor • Tradición</span>
        <div className="separador"></div>
        <span>© {new Date().getFullYear()} Armada Nacional de Colombia</span>
      </section>
    </Container>
  );
}
const Container = styled.div`
  display: flex;
  flex-direction: column;
  font-size: 12.2px;
  color: #6b87a3;
  gap:5px;
  margin:10px;
  .lock {
    border-bottom: 1px solid rgba(145, 164, 183,0.3);
    gap:5px;
    display:flex;
    align-items:center;
  }
  .derechos {
    display: flex;
    justify-content: space-between;
    align-items:center;
   .separador{
    width:1px;
    background-color:rgba(145, 164, 183,0.3);
    margin-top:4px;
    height:80%;
    align-items:center;
    display:flex;
   }
    span{
      margin-top:5px;
    }
  }
`;