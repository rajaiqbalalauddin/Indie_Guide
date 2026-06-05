import { createBrowserRouter } from "react-router";
import { PhoneLayout } from "./components/PhoneLayout";
import { MainLayout } from "./components/MainLayout";
import { Home } from "./components/Home";
import { SelectionPage } from "./components/SelectionPage";
import { LoadingScreen } from "./components/LoadingScreen";
import { ResultScreen } from "./components/ResultScreen";

export const router = createBrowserRouter([
  {
    element: <PhoneLayout />,
    children: [
      {
        element: <MainLayout />,
        children: [
          { index: true, element: <Home /> },
        ],
      },
      {
        path: "/selection",
        element: <SelectionPage />,
      },
      {
        path: "/loading",
        element: <LoadingScreen />,
      },
      {
        path: "/result",
        element: <ResultScreen />,
      },
    ],
  },
]);
